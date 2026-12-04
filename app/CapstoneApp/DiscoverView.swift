//
//  DiscoverView.swift
//  CapstoneApp
//
//  Created by Hayden Clark on 2026-11-09.
//

import SwiftUI

struct DiscoverView: View {
    @State private var selectedItem: Int = 1
    var body: some View {
        VStack {
            Picker(selection: $selectedItem) {
                Text("All Events").tag(1)
                Text("Sports & Intramural").tag(2)
                Text("Clubs & Activities").tag(3)
            } label: {
                Text("Categories")
            }
            .pickerStyle(.segmented)

            List {
                EventSection()
                EventSection("Tomorrow")
                EventSection("Wednesday Dec. 3")
            }
        }
        .navigationTitle("Discover")
        .navigationBarTitleDisplayMode(.inline)
    }
}

struct EventSection: View {
    @Namespace private var namespace
    var title: String

    init(_ title: String = "Today's Events") {
        self.title = title
    }

    var body: some View {
        Section {
            ForEach(0..<3, id: \.self) { _ in
                NavigationLink {
                    EventDetailView()
                } label: {
                    EventItem()
                        .tint(Color.primary)
                }
            }
            NavigationLink {
                EventDetailView()
            } label: {
                Text("View 4 more...")
                    .tint(Color.primary)
            }
        } header: {
            Button {
                print(Date.now)
            } label: {
                HStack {
                    Text(title)
                        .font(.title2)
                        .fontWidth(.expanded)
                        .bold()
                        .lineLimit(1, reservesSpace: true)
                        .truncationMode(.tail)
                    Image(systemName: "chevron.right")
                        .fontWeight(.semibold)
                        .opacity(0.7)
                }
            }
        }
    }

}

struct EventItem: View {
    var body: some View {
        HStack(alignment: .center) {
            Image("wit-example")
                .resizable()
                .scaledToFill()
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .frame(width: 75, height: 75)
            VStack(alignment: .leading) {
                HStack {
                    Text("Women in Technology")
                        .font(.subheadline.smallCaps())
                        .lineLimit(1)
                    Image(systemName: "checkmark.circle.badge.questionmark")
                        .imageScale(.small)
                }
                if Int.random(in: 0...1) % 2 == 0 {
                    Text("short event title name")
                        .lineLimit(3, reservesSpace: false)
                        .multilineTextAlignment(.leading)
                        .font(.headline)
                } else {
                    Text("event title name that spans at most 2 lines and gets truncated at the end of it")
                        .lineLimit(2, reservesSpace: false)
                        .multilineTextAlignment(.leading)
                        .font(.headline)
                }
                Text("join us for an event that has a very long description that can span at most 2 lines")
                    .lineLimit(2, reservesSpace: true)
                    .multilineTextAlignment(.leading)
                    .font(.subheadline)
                Text(
                    Date.now.addingTimeInterval(60 * 60 * 24 * 5),
                    format: Date.FormatStyle(date: .abbreviated,
                                             time: .shortened)
                    .year(.omitted).weekday(.abbreviated)
                )
                .font(.footnote.smallCaps())
            }
        }

    }
}


#Preview {
    NavigationStack {
        DiscoverView()
    }
}
