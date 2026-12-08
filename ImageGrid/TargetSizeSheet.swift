//
//  TargetSizeSheet.swift
//  ImageGrid
//

import SwiftUI

/// The dialog where the user says what size of paper the drawing is for.
struct TargetSizeSheet: View
{
    @Binding var Target: TargetSize?
    @State private var Draft: TargetSize
    @Environment(\.dismiss) private var Dismiss
    
    init(Target: Binding<TargetSize?>)
    {
        _Target = Target
        _Draft = State(initialValue: Target.wrappedValue ?? TargetSize())
    }
    
    var body: some View
    {
        NavigationStack
        {
            Form
            {
                Section("Paper")
                {
                    Picker("Size", selection: Binding(get: { Draft.PaperName },
                                                      set: { Draft.Select($0) }))
                    {
                        Section("US")
                        {
                            ForEach(PaperSize.US)
                            {
                                Size in
                                Text("\(Size.Name) (\(Size.Summary))").tag(Size.Name)
                            }
                        }
                        Section("Metric")
                        {
                            ForEach(PaperSize.Metric)
                            {
                                Size in
                                Text("\(Size.Name) (\(Size.Summary))").tag(Size.Name)
                            }
                        }
                        Text("Custom").tag(PaperSize.CustomName)
                    }
                    .pickerStyle(.menu)
                    Picker("Orientation", selection: $Draft.IsLandscape)
                    {
                        Text("Portrait").tag(false)
                        Text("Landscape").tag(true)
                    }
                    .pickerStyle(.segmented)
                }
                Section
                {
                    HStack
                    {
                        Text("Width")
                        TextField("Width",
                                  value: Binding(get: { Draft.Width },
                                                 set: { Draft.Width = $0; Draft.PaperName = PaperSize.CustomName }),
                                  format: .number)
                            .multilineTextAlignment(.trailing)
                            .keyboardType(.decimalPad)
                        Text(Draft.Unit.Abbreviation)
                    }
                    HStack
                    {
                        Text("Height")
                        TextField("Height",
                                  value: Binding(get: { Draft.Height },
                                                 set: { Draft.Height = $0; Draft.PaperName = PaperSize.CustomName }),
                                  format: .number)
                            .multilineTextAlignment(.trailing)
                            .keyboardType(.decimalPad)
                        Text(Draft.Unit.Abbreviation)
                    }
                    Picker("Units", selection: Binding(get: { Draft.Unit },
                                                       set: { Draft.ChangeUnit(to: $0) }))
                    {
                        ForEach(PaperUnit.allCases)
                        {
                            Unit in
                            Text(Unit.Name).tag(Unit)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                header:
                {
                    Text("Dimensions")
                }
                footer:
                {
                    Text("Choose a size above, or type your own. Typing a size selects Custom.")
                }
                Section
                {
                    HStack
                    {
                        Text("Border")
                        TextField("Border", value: $Draft.BorderPercent, format: .number)
                            .multilineTextAlignment(.trailing)
                            .keyboardType(.decimalPad)
                        Text("%")
                    }
                }
                footer:
                {
                    Text("The image\u{2019}s longest side fills the paper\u{2019}s matching side, inside this border on each end. The other side follows from the image\u{2019}s shape. From 0 to \(Int(TargetSize.LargestBorderPercent)) percent.")
                }
                Section
                {
                    Toggle("Show Dimensions", isOn: $Draft.ShowDimensions)
                    Toggle("Show Tick Marks", isOn: $Draft.ShowTicks)
                }
                header:
                {
                    Text("Grid")
                }
                footer:
                {
                    Text("Dimensions are the lengths written in each square. Tick marks divide every square evenly (into eighths for inches, tenths for metric), with a longer mark at the middle, so you can read a position within a square and its distance from the edge.")
                }
                Section
                {
                    Button("Clear Size", role: .destructive)
                    {
                        Target = nil
                        Dismiss()
                    }
                    .disabled(Target == nil)
                }
            }
            .navigationTitle("Drawing Size")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar
            {
                ToolbarItem(placement: .cancellationAction)
                {
                    Button("Cancel")
                    {
                        Dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction)
                {
                    Button("Apply")
                    {
                        Target = Draft
                        Dismiss()
                    }
                    .disabled(!Draft.IsValid)
                }
            }
        }
    }
}
