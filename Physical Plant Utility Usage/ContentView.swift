//
//  ContentView.swift
//  Physical Plant Utility Usage
//
//  Created by Joe Ross on 7/14/26.
//

import SwiftUI

struct ContentView: View {
    @State private var model = PlanningModel()

    private var results: PlanningResults {
        model.results
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    headlineSection
                    resourceSummary
                    runtimeSection
                    boilerSection
                    generatorSection
                    coolingTowerSection
                    assumptionsSection
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .principal) {
                    Text("Emergency Utilities Consumption")
                        .font(.headline.weight(.semibold))
                        .multilineTextAlignment(.center)
                        .lineLimit(2)
                        .minimumScaleFactor(0.75)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
    }

    private var headlineSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Label("Planning Calculator", systemImage: "fuelpump.fill")
                .font(.headline)
                .foregroundStyle(.secondary)

            Text("Fuel and water readiness")
                .font(.largeTitle.weight(.bold))
                .fixedSize(horizontal: false, vertical: true)

            Text("Estimate boiler fuel, generator fuel, cooling tower makeup, boiler makeup, and usable tank runtime from editable emergency-planning assumptions.")
                .font(.body)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .sectionContainer()
    }

    private var resourceSummary: some View {
        LazyVGrid(columns: [GridItem(.adaptive(minimum: 150), spacing: 12)], spacing: 12) {
            MetricCard(title: "Planning fuel", value: results.totalFuelGPH.formatted(.number.precision(.fractionLength(1))), unit: "gal/hr", systemImage: "fuelpump")
            MetricCard(title: "Timeframe fuel", value: results.fuelForTimeframe.formatted(.number.precision(.fractionLength(0))), unit: "gal", systemImage: "calendar")
            MetricCard(title: "Planning water", value: results.totalWaterGPD.formatted(.number.precision(.fractionLength(0))), unit: "gal/day", systemImage: "drop.fill")
            MetricCard(title: "Timeframe water", value: results.waterForTimeframe.formatted(.number.precision(.fractionLength(0))), unit: "gal", systemImage: "clock")
        }
    }

    private var runtimeSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "Runtime", systemImage: "timer")

            SliderInput(title: "Timeframe window", value: $model.timeframeHours, range: 24...168, step: 12, unit: "hr")
            SliderInput(title: "Fuel on site", value: $model.fuelOnSiteGallons, range: 0...100000, step: 500, unit: "gal")
            SliderInput(title: "Usable tank volume", value: $model.usableTankFractionPercent, range: 75...100, step: 1, unit: "%")
            SliderInput(title: "Safety margin", value: $model.safetyMarginPercent, range: 0...35, step: 1, unit: "%")

            Divider()

            HStack(alignment: .firstTextBaseline) {
                Text("Estimated runtime")
                    .font(.headline)
                Spacer()
                Text(results.runtimeHours.formatted(.number.precision(.fractionLength(1))))
                    .font(.title2.weight(.semibold))
                Text("hr")
                    .foregroundStyle(.secondary)
            }
        }
        .sectionContainer()
    }

    private var boilerSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "Boiler", systemImage: "flame.fill")

            SliderInput(title: "Boiler size", value: $model.boilerHorsepower, range: 0...2000, step: 25, unit: "BHP")
            SliderInput(title: "Boiler load", value: $model.boilerLoadPercent, range: 0...100, step: 5, unit: "%")
            SliderInput(title: "Fuel HHV", value: $model.fuelHeatingValue, range: 130000...145000, step: 500, unit: "BTU/gal")
            SliderInput(title: "Efficiency", value: $model.boilerEfficiencyPercent, range: 70...90, step: 1, unit: "%")
            SliderInput(title: "Condensate return", value: $model.condensateReturnPercent, range: 0...95, step: 5, unit: "%")
            SliderInput(title: "Boiler blowdown", value: $model.boilerBlowdownPercent, range: 0...10, step: 0.5, unit: "%")

            ResultRow(title: "Boiler fuel", value: results.boilerFuelGPH, unit: "gal/hr")
            ResultRow(title: "Boiler makeup", value: results.boilerWaterGPH, unit: "gal/hr")
        }
        .sectionContainer()
    }

    private var generatorSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "Generator", systemImage: "bolt.fill")

            SliderInput(title: "Generator rating", value: $model.generatorKW, range: 0...3000, step: 25, unit: "kW")
            SliderInput(title: "Generator load", value: $model.generatorLoadPercent, range: 0...100, step: 5, unit: "%")
            SliderInput(title: "Full-load rate", value: $model.generatorFullLoadGallonsPerKWH, range: 0.055...0.085, step: 0.001, unit: "gal/kWh")

            ResultRow(title: "Interpolated load factor", value: results.generatorLoadFactor * 100, unit: "%")
            ResultRow(title: "Generator fuel", value: results.generatorFuelGPH, unit: "gal/hr")
        }
        .sectionContainer()
    }

    private var coolingTowerSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            SectionHeader(title: "Cooling Tower", systemImage: "drop.triangle.fill")

            SliderInput(title: "Cooling load", value: $model.coolingTowerTons, range: 0...5000, step: 25, unit: "tons")
            SliderInput(title: "Tower load", value: $model.coolingTowerLoadPercent, range: 0...100, step: 5, unit: "%")
            SliderInput(title: "Cycles of concentration", value: $model.cyclesOfConcentration, range: 2...8, step: 0.5, unit: "COC")
            SliderInput(title: "Drift rate", value: $model.driftPercentOfCirculation, range: 0...0.05, step: 0.001, unit: "%")

            ResultRow(title: "Evaporation", value: results.towerEvaporationGPM, unit: "gpm")
            ResultRow(title: "Blowdown", value: results.towerBlowdownGPM, unit: "gpm")
            ResultRow(title: "Drift", value: results.towerDriftGPM, unit: "gpm")
            ResultRow(title: "Tower makeup", value: results.towerMakeupGPD, unit: "gal/day")
        }
        .sectionContainer()
    }

    private var assumptionsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: "Assumptions", systemImage: "checklist")

            AssumptionRow(text: "Boiler fuel uses BHP x 33,475 BTU/hr, adjusted for load, fuel HHV, and boiler efficiency.")
            AssumptionRow(text: "Generator fuel interpolates typical diesel load behavior, where light-load fuel use is not linear with kW output.")
            AssumptionRow(text: "Cooling tower makeup includes evaporation, blowdown from cycles of concentration, and drift from circulation rate.")
            AssumptionRow(text: "Planning totals apply the safety margin; timeframe totals use the adjustable hour window, defaulting to 96 hours.")
            AssumptionRow(text: "Tank runtime uses usable tank volume divided by planning fuel rate.")
        }
        .sectionContainer()
    }
}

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
    private let model: PlanningModel

    init(model: PlanningModel) {
        self.model = model
    }

    var boilerFuelGPH: Double {
        guard model.fuelHeatingValue > 0, boilerEfficiency > 0 else { return 0 }
        return model.boilerHorsepower * 33475 * boilerLoad / boilerEfficiency / model.fuelHeatingValue
    }

    var boilerWaterGPH: Double {
        let steamPoundsPerHour = model.boilerHorsepower * 34.5 * boilerLoad
        let feedwaterGPH = steamPoundsPerHour / 8.34
        let condensateLossGPH = feedwaterGPH * (1 - condensateReturn)
        let blowdownGPH = feedwaterGPH * boilerBlowdown
        return condensateLossGPH + blowdownGPH
    }

    var generatorLoadFactor: Double {
        interpolatedGeneratorFuelFraction(for: model.generatorLoadPercent)
    }

    var generatorFuelGPH: Double {
        model.generatorKW * model.generatorFullLoadGallonsPerKWH * generatorLoadFactor
    }

    var towerEvaporationGPM: Double {
        model.coolingTowerTons * towerLoad * 0.03
    }

    var towerBlowdownGPM: Double {
        guard model.cyclesOfConcentration > 1 else { return 0 }
        return towerEvaporationGPM / (model.cyclesOfConcentration - 1)
    }

    var towerDriftGPM: Double {
        let circulationGPM = model.coolingTowerTons * towerLoad * 3
        return circulationGPM * model.driftPercentOfCirculation / 100
    }

    var towerMakeupGPD: Double {
        (towerEvaporationGPM + towerBlowdownGPM + towerDriftGPM) * 1440
    }

    var totalFuelGPH: Double {
        (boilerFuelGPH + generatorFuelGPH) * safetyMultiplier
    }

    var dailyFuelGallons: Double {
        totalFuelGPH * 24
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

    var runtimeHours: Double {
        guard totalFuelGPH > 0 else { return 0 }
        return model.fuelOnSiteGallons * usableTankFraction / totalFuelGPH
    }

    private var boilerLoad: Double { model.boilerLoadPercent / 100 }
    private var towerLoad: Double { model.coolingTowerLoadPercent / 100 }
    private var boilerEfficiency: Double { model.boilerEfficiencyPercent / 100 }
    private var condensateReturn: Double { model.condensateReturnPercent / 100 }
    private var boilerBlowdown: Double { model.boilerBlowdownPercent / 100 }
    private var usableTankFraction: Double { model.usableTankFractionPercent / 100 }
    private var safetyMultiplier: Double { 1 + model.safetyMarginPercent / 100 }

    private func interpolatedGeneratorFuelFraction(for loadPercent: Double) -> Double {
        let points: [(load: Double, fuelFraction: Double)] = [
            (0, 0),
            (25, 0.35),
            (50, 0.55),
            (75, 0.75),
            (100, 1.0)
        ]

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

struct MetricCard: View {
    let title: String
    let value: String
    let unit: String
    let systemImage: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: systemImage)
                .font(.title3)
                .foregroundStyle(.tint)
                .frame(width: 32, height: 32)
                .background(Color.accentColor.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))

            Text(title)
                .font(.caption.weight(.semibold))
                .foregroundStyle(.secondary)
                .lineLimit(2)
                .minimumScaleFactor(0.8)

            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(value)
                    .font(.title3.weight(.bold))
                    .minimumScaleFactor(0.7)
                    .lineLimit(1)
                Text(unit)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 8))
    }
}

struct SectionHeader: View {
    let title: String
    let systemImage: String

    var body: some View {
        Label(title, systemImage: systemImage)
            .font(.title3.weight(.semibold))
    }
}

struct SliderInput: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let step: Double
    let unit: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(title)
                    .font(.subheadline.weight(.medium))
                    .lineLimit(2)
                    .minimumScaleFactor(0.75)
                Spacer(minLength: 8)
                Text(formattedValue)
                    .font(.subheadline.monospacedDigit().weight(.semibold))
                Text(unit)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Slider(value: $value, in: range, step: step)
        }
    }

    private var formattedValue: String {
        if step < 0.01 {
            value.formatted(.number.precision(.fractionLength(3)))
        } else if step < 1 {
            value.formatted(.number.precision(.fractionLength(1)))
        } else {
            value.formatted(.number.precision(.fractionLength(0)))
        }
    }
}

struct ResultRow: View {
    let title: String
    let value: Double
    let unit: String

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .foregroundStyle(.secondary)
                .lineLimit(2)
                .minimumScaleFactor(0.75)
            Spacer(minLength: 8)
            Text(value.formatted(.number.precision(.fractionLength(value < 10 ? 2 : 1))))
                .font(.body.monospacedDigit().weight(.semibold))
            Text(unit)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
    }
}

struct AssumptionRow: View {
    let text: String

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "checkmark.circle.fill")
                .foregroundStyle(.green)
                .padding(.top, 2)
            Text(text)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

private extension View {
    func sectionContainer() -> some View {
        self
            .padding(16)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 8))
    }
}

#Preview {
    ContentView()
}
