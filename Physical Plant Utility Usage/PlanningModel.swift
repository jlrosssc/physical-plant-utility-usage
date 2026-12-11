//
//  PlanningModel.swift
//  Physical Plant Utility Usage
//
//  Pure calculation layer (no UI) so results can be unit tested.
//

import Foundation

struct PlanningModel {
    var boilerHorsepower = 300.0
    var boilerLoadPercent = 80.0
    var fuelHeatingValue = 138500.0
    var boilerEfficiencyPercent = 82.0
    var condensateReturnPercent = 80.0
    var boilerBlowdownPercent = 3.0

    var generatorKW = 750.0
    var generatorLoadPercent = 75.0
    var generatorFullLoadGallonsPerKWH = 0.07

    var coolingTowerTons = 1720.0
    var coolingTowerLoadPercent = 100.0
    var cyclesOfConcentration = 4.0
    var driftPercentOfCirculation = 0.005

    var timeframeHours = 96.0
    var fuelOnSiteGallons = 10000.0
    var usableTankFractionPercent = 90.0
    var safetyMarginPercent = 15.0

    var results: PlanningResults {
        PlanningResults(model: self)
    }
}

struct PlanningResults {
    /// Generator fuel use as a fraction of full-load fuel use, by load percent.
    /// A running diesel set burns roughly 10-15% of full-load fuel at no load,
    /// so the curve starts at 0.12 rather than 0. A load of exactly 0% is
    /// treated as "generator not running" and uses no fuel.
    static let generatorFuelCurve: [(load: Double, fuelFraction: Double)] = [
        (0, 0.12),
        (25, 0.35),
        (50, 0.55),
        (75, 0.75),
        (100, 1.0)
    ]

    /// Pounds of steam per hour per boiler horsepower ("from and at 212 F").
    static let steamPoundsPerBHP = 34.5
    /// Pounds of water per gallon (standard conversion).
    static let poundsPerGallon = 8.34
    /// Cooling tower evaporation, gpm per ton (about 15,000 BTU/hr/ton, ~1,000 BTU/lb).
    static let evaporationGPMPerTon = 0.03
    /// Condenser water circulation, gpm per ton.
    static let circulationGPMPerTon = 3.0

    private let model: PlanningModel

    init(model: PlanningModel) {
        self.model = model
    }

    // MARK: Boiler

    var boilerFuelGPH: Double {
        guard model.fuelHeatingValue > 0, boilerEfficiency > 0 else { return 0 }
        return model.boilerHorsepower * 33475 * boilerLoad / boilerEfficiency / model.fuelHeatingValue
    }

    /// Steam actually delivered to the plant (gal/hr of water equivalent).
    var boilerSteamGPH: Double {
        model.boilerHorsepower * Self.steamPoundsPerBHP * boilerLoad / Self.poundsPerGallon
    }

    /// Makeup = steam not returned as condensate + blowdown.
    /// Blowdown is a percentage of feedwater, and feedwater = steam + blowdown,
    /// so feedwater = steam / (1 - blowdown fraction).
    var boilerWaterGPH: Double {
        let blowdownFraction = min(boilerBlowdown, 0.99)
        let feedwaterGPH = boilerSteamGPH / (1 - blowdownFraction)
        let blowdownGPH = feedwaterGPH * blowdownFraction
        let condensateLossGPH = boilerSteamGPH * (1 - condensateReturn)
        return condensateLossGPH + blowdownGPH
    }

    // MARK: Generator

    /// Fuel fraction of full-load consumption at the selected load (not the load itself).
    var generatorFuelFraction: Double {
        guard model.generatorLoadPercent > 0 else { return 0 }
        return Self.interpolatedGeneratorFuelFraction(for: model.generatorLoadPercent)
    }

    var generatorFuelGPH: Double {
        model.generatorKW * model.generatorFullLoadGallonsPerKWH * generatorFuelFraction
    }

    // MARK: Cooling tower

    var towerEvaporationGPM: Double {
        model.coolingTowerTons * towerLoad * Self.evaporationGPMPerTon
    }

    /// Circulation is held at the full-load rate (pumps typically run constant),
    /// which is the conservative choice for drift.
    var towerDriftGPM: Double {
        let circulationGPM = model.coolingTowerTons * Self.circulationGPMPerTon
        return circulationGPM * model.driftPercentOfCirculation / 100
    }

    /// Blowdown = E / (COC - 1) - drift, since drift already removes some solids.
    var towerBlowdownGPM: Double {
        guard model.cyclesOfConcentration > 1 else { return 0 }
        return max(0, towerEvaporationGPM / (model.cyclesOfConcentration - 1) - towerDriftGPM)
    }

    var towerMakeupGPD: Double {
        (towerEvaporationGPM + towerBlowdownGPM + towerDriftGPM) * 1440
    }

    // MARK: Totals

    var totalFuelGPH: Double {
        (boilerFuelGPH + generatorFuelGPH) * safetyMultiplier
    }

    var fuelForTimeframe: Double {
        totalFuelGPH * model.timeframeHours
    }

    var totalWaterGPD: Double {
        (towerMakeupGPD + boilerWaterGPH * 24) * safetyMultiplier
    }

    var waterForTimeframe: Double {
        totalWaterGPD * model.timeframeHours / 24
    }

    var usableFuelGallons: Double {
        model.fuelOnSiteGallons * usableTankFraction
    }

    /// Hours the usable fuel lasts at the planning burn rate (includes safety margin).
    /// `nil` means nothing is burning, i.e. runtime is unlimited.
    var runtimeHours: Double? {
        guard totalFuelGPH > 0 else { return nil }
        return usableFuelGallons / totalFuelGPH
    }

    /// Gallons short of covering the timeframe window (0 if covered).
    var fuelShortfallGallons: Double {
        max(0, fuelForTimeframe - usableFuelGallons)
    }

    /// Hours of the timeframe window not covered by on-site fuel (0 if covered).
    var runtimeShortfallHours: Double {
        guard let runtime = runtimeHours else { return 0 }
        return max(0, model.timeframeHours - runtime)
    }

    var isFuelSufficient: Bool {
        fuelShortfallGallons <= 0
    }

    // MARK: Helpers

    private var boilerLoad: Double { model.boilerLoadPercent / 100 }
    private var towerLoad: Double { model.coolingTowerLoadPercent / 100 }
    private var boilerEfficiency: Double { model.boilerEfficiencyPercent / 100 }
    private var condensateReturn: Double { model.condensateReturnPercent / 100 }
    private var boilerBlowdown: Double { model.boilerBlowdownPercent / 100 }
    private var usableTankFraction: Double { model.usableTankFractionPercent / 100 }
    private var safetyMultiplier: Double { 1 + model.safetyMarginPercent / 100 }

    static func interpolatedGeneratorFuelFraction(for loadPercent: Double) -> Double {
        let points = generatorFuelCurve
        let clampedLoad = min(max(loadPercent, 0), 100)

        for index in 1..<points.count {
            let lower = points[index - 1]
            let upper = points[index]

            if clampedLoad <= upper.load {
                let span = upper.load - lower.load
                guard span > 0 else { return upper.fuelFraction }
                let progress = (clampedLoad - lower.load) / span
                return lower.fuelFraction + (upper.fuelFraction - lower.fuelFraction) * progress
            }
        }

        return 1
    }
}
