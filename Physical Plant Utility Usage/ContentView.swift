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
            .background(Color.appGroupedBackground)
            .navigationTitle("")
            #if os(iOS)
            .navigationBarTitleDisplayMode(.inline)
            #endif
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
                if let runtime = results.runtimeHours {
                    Text(runtime.formatted(.number.precision(.fractionLength(1))))
                        .font(.title2.weight(.semibold))
                    Text("hr")
                        .foregroundStyle(.secondary)
                } else {
                    Text("Unlimited (no burn)")
                        .font(.title2.weight(.semibold))
                }
            }

            fuelStatusBanner
        }
        .sectionContainer()
    }

    private var fuelStatusBanner: some View {
        let sufficient = results.isFuelSufficient
        return HStack(alignment: .top, spacing: 10) {
            Image(systemName: sufficient ? "checkmark.seal.fill" : "exclamationmark.triangle.fill")
                .foregroundStyle(sufficient ? .green : .red)
            VStack(alignment: .leading, spacing: 2) {
                if sufficient {
                    Text("On-site fuel covers the \(Int(model.timeframeHours))-hour window.")
                        .font(.subheadline.weight(.semibold))
                } else {
                    Text("Fuel shortfall: \(results.fuelShortfallGallons.formatted(.number.precision(.fractionLength(0)))) gal")
                        .font(.subheadline.weight(.semibold))
                    Text("Uncovered: \(results.runtimeShortfallHours.formatted(.number.precision(.fractionLength(1)))) hr of the \(Int(model.timeframeHours))-hour window.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 0)
        }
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

            ResultRow(title: "Fuel use vs. full load", value: results.generatorFuelFraction * 100, unit: "%")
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
            AssumptionRow(text: "Generator fuel interpolates typical diesel load behavior: a running set burns about 12% of full-load fuel at no load, and fuel use is not linear with kW. A load of 0% means the generator is off.")
            AssumptionRow(text: "Boiler and generator are assumed to burn the same fuel from the same tank at the heating value shown.")
            AssumptionRow(text: "Boiler makeup covers uncondensed steam plus blowdown (a percentage of feedwater). Tower blowdown is net of drift, and drift uses full circulation flow.")
            AssumptionRow(text: "Loads are steady-state; efficiency does not vary with load, and startup surges and other water uses (domestic, fire) are not included.")
            AssumptionRow(text: "Cooling tower makeup includes evaporation, blowdown from cycles of concentration, and drift from circulation rate.")
            AssumptionRow(text: "Planning totals apply the safety margin; timeframe totals use the adjustable hour window, defaulting to 96 hours.")
            AssumptionRow(text: "Tank runtime uses usable fuel divided by the planning fuel rate (safety margin included) and is compared against the timeframe window.")
        }
        .sectionContainer()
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
        .background(Color.appCardBackground, in: RoundedRectangle(cornerRadius: 8))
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

extension Color {
    static var appGroupedBackground: Color {
        #if canImport(UIKit)
        Color(.systemGroupedBackground)
        #else
        Color(nsColor: .windowBackgroundColor)
        #endif
    }

    static var appCardBackground: Color {
        #if canImport(UIKit)
        Color(.secondarySystemGroupedBackground)
        #else
        Color(nsColor: .controlBackgroundColor)
        #endif
    }
}

private extension View {
    func sectionContainer() -> some View {
        self
            .padding(16)
            .background(Color.appCardBackground, in: RoundedRectangle(cornerRadius: 8))
    }
}

#Preview {
    ContentView()
}
