import SwiftUI

/// One colour and one symbol per kind of data, as in Apple Health. The web twin is `.cat-*` in src/index.css.
enum HealthCategory {
    case medications, heart, sleep, activity, labs

    var color: Color {
        switch self {
        case .medications: .accentColor
        case .heart: .red
        case .sleep: .indigo
        case .activity: .orange
        case .labs: .green
        }
    }

    var symbol: String {
        switch self {
        case .medications: "pills.fill"
        case .heart: "heart.fill"
        case .sleep: "bed.double.fill"
        case .activity: "flame.fill"
        case .labs: "cross.vial.fill"
        }
    }
}

/// The Health app's card: category in colour, date on the right, one big rounded number, a small chart.
struct SummaryCard<Extra: View>: View {
    let category: HealthCategory
    let title: String
    var detail: String?
    var value: String?
    var unit: String?
    var bars: [Double]
    let extra: Extra

    init(category: HealthCategory, title: String, detail: String? = nil, value: String? = nil,
         unit: String? = nil, bars: [Double] = [], @ViewBuilder extra: () -> Extra) {
        self.category = category
        self.title = title
        self.detail = detail
        self.value = value
        self.unit = unit
        self.bars = bars
        self.extra = extra()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Label(title, systemImage: category.symbol)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(category.color)
                Spacer()
                if let detail {
                    Text(detail)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            if let value {
                HStack(alignment: .bottom) {
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text(value)
                            .font(.system(.title, design: .rounded).weight(.semibold))
                        if let unit {
                            Text(unit)
                                .font(.system(.body, design: .rounded).weight(.semibold))
                                .foregroundStyle(.secondary)
                        }
                    }
                    Spacer()
                    BarStrip(values: bars, color: category.color)
                }
                .padding(.top, 8)
            }
            extra
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .summarySurface()
        .accessibilityElement(children: .contain)
    }
}

extension SummaryCard where Extra == EmptyView {
    init(category: HealthCategory, title: String, detail: String? = nil, value: String? = nil,
         unit: String? = nil, bars: [Double] = []) {
        self.init(category: category, title: title, detail: detail, value: value, unit: unit, bars: bars) { EmptyView() }
    }
}

/// The last readings as bars, the newest in full colour.
private struct BarStrip: View {
    let values: [Double]
    let color: Color

    var body: some View {
        if values.count > 1, let low = values.min(), let high = values.max() {
            HStack(alignment: .bottom, spacing: 4) {
                ForEach(values.indices, id: \.self) { index in
                    Capsule()
                        .fill(color.opacity(index == values.count - 1 ? 1 : 0.3))
                        .frame(width: 6, height: 8 + 28 * (high > low ? (values[index] - low) / (high - low) : 0))
                }
            }
            .accessibilityHidden(true)
        }
    }
}

struct SectionTitle: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(.title2.bold())
            .accessibilityAddTraits(.isHeader)
    }
}

struct ShowAllRow: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        HStack {
            Text(text)
            Spacer()
            Image(systemName: "chevron.right")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(.horizontal, 16)
        .frame(minHeight: 48)
        .summarySurface()
        .contentShape(Rectangle())
    }
}

extension View {
    func summarySurface() -> some View {
        background(Color.groupedCard, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
    }
}

extension Color {
    static var groupedBackground: Color {
        #if os(macOS)
        Color(nsColor: .windowBackgroundColor)
        #else
        Color(.systemGroupedBackground)
        #endif
    }

    static var groupedCard: Color {
        #if os(macOS)
        Color(nsColor: .controlBackgroundColor)
        #else
        Color(.secondarySystemGroupedBackground)
        #endif
    }
}
