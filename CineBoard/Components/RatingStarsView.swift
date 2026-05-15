import SwiftUI

struct RatingStarsView: View {
    @Binding var stars: Int
    var readonly: Bool = false
    var size: CGFloat = 28

    init(stars: Binding<Int>, readonly: Bool = false, size: CGFloat = 28) {
        self._stars = stars
        self.readonly = readonly
        self.size = size
    }

    /// Static rendering for read-only contexts (e.g. detail header from
    /// vote_average converted to 0...5).
    init(value: Double, size: CGFloat = 18) {
        let normalized = max(0, min(5, Int(round(value / 2.0))))
        self._stars = .constant(normalized)
        self.readonly = true
        self.size = size
    }

    var body: some View {
        HStack(spacing: 4) {
            ForEach(1...5, id: \.self) { index in
                Image(systemName: index <= stars ? "star.fill" : "star")
                    .font(.system(size: size))
                    .foregroundStyle(index <= stars ? Color.accentColor : .secondary)
                    .accessibilityHidden(true)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        guard !readonly else { return }
                        stars = (stars == index) ? index - 1 : index
                    }
            }
        }
        .accessibilityElement()
        .accessibilityLabel(L.reviewStarsLabel)
        .accessibilityValue("\(stars) / 5")
    }
}

#Preview("0 stars") {
    RatingStarsView(stars: .constant(0))
}

#Preview("3 stars") {
    RatingStarsView(stars: .constant(3))
}

#Preview("5 stars") {
    RatingStarsView(stars: .constant(5))
}

#Preview("readonly, value=8.4") {
    RatingStarsView(value: 8.4)
}
