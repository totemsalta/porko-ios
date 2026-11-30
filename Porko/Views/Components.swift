import SwiftUI

struct ProgressBar: View {
    var progress: Double

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(PorkoColor.night.opacity(0.08))
                Capsule()
                    .fill(PorkoColor.green)
                    .frame(width: max(0, geo.size.width * min(max(progress, 0), 1)))
            }
        }
        .frame(height: 8)
        .accessibilityLabel("Progreso \(Int((progress * 100).rounded())) por ciento")
    }
}

struct ProgressRing: View {
    var progress: Double

    var body: some View {
        ZStack {
            Circle()
                .stroke(PorkoColor.night.opacity(0.08), lineWidth: 16)
            Circle()
                .trim(from: 0, to: min(max(progress, 0), 1))
                .stroke(PorkoColor.green, style: StrokeStyle(lineWidth: 16, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.spring(response: 0.6, dampingFraction: 0.8), value: progress)
        }
    }
}

struct SummaryChip: View {
    var title: String
    var value: String
    var tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.system(.subheadline, design: .rounded).weight(.medium))
                .foregroundStyle(PorkoColor.inkSoft)
            Text(value)
                .font(.system(.title3, design: .rounded).weight(.bold))
                .foregroundStyle(PorkoColor.night)
                .minimumScaleFactor(0.7)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(alignment: .leading) {
            RoundedRectangle(cornerRadius: 2)
                .fill(tint)
                .frame(width: 4)
                .padding(.vertical, 12)
        }
    }
}

struct PorkoSummaryCard: View {
    var porko: Porko

    private var youOwe: Bool {
        porko.participants.first(where: \.isCurrentUser)?.paidAt == nil
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                Text(porko.emoji)
                    .font(.system(size: 28))
                    .frame(width: 56, height: 56)
                    .background(PorkoColor.tint(porko.tint).opacity(0.22))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                VStack(alignment: .leading, spacing: 4) {
                    Text(porko.title)
                        .font(.system(.headline, design: .rounded).weight(.bold))
                        .foregroundStyle(PorkoColor.night)
                        .multilineTextAlignment(.leading)
                    Text("\(porko.paidCount) de \(porko.participants.count) · \(PorkoDates.pretty(porko.eventDate))")
                        .font(.system(.subheadline, design: .rounded))
                        .foregroundStyle(PorkoColor.inkSoft)
                }
                Spacer(minLength: 4)
            }
            HStack(alignment: .firstTextBaseline) {
                Text(Money.format(porko.collected))
                    .font(.system(.title3, design: .rounded).weight(.bold))
                    .foregroundStyle(PorkoColor.night)
                Text("de \(Money.format(porko.targetAmount))")
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(PorkoColor.inkSoft)
                Spacer()
                if porko.isComplete {
                    Text("Completo")
                        .font(.system(.caption, design: .rounded).weight(.bold))
                        .foregroundStyle(PorkoColor.teal)
                } else if youOwe {
                    Text("Te falta")
                        .font(.system(.caption, design: .rounded).weight(.bold))
                        .foregroundStyle(PorkoColor.coral)
                }
            }
            ProgressBar(progress: porko.progress)
        }
        .padding(16)
        .background(Color.white)
        .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
        .shadow(color: PorkoColor.night.opacity(0.06), radius: 14, y: 8)
    }
}

struct InAppBanner: View {
    var notice: InAppNotice

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(notice.text)
                .font(.system(.body, design: .rounded).weight(.bold))
                .foregroundStyle(PorkoColor.cream)
                .fixedSize(horizontal: false, vertical: true)
            if let footnote = notice.footnote {
                Text(footnote)
                    .font(.system(.footnote, design: .rounded))
                    .foregroundStyle(PorkoColor.cream.opacity(0.75))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(PorkoColor.night)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .shadow(color: PorkoColor.night.opacity(0.25), radius: 16, y: 8)
        .padding(.horizontal, 16)
        .padding(.bottom, 10)
        .accessibilityLabel(notice.text)
    }
}

struct SectionLabel: View {
    var text: String

    var body: some View {
        Text(text)
            .font(.system(.subheadline, design: .rounded).weight(.bold))
            .foregroundStyle(PorkoColor.inkSoft)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
