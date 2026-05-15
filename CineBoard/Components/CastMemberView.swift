import SwiftUI

struct CastMemberView: View {
    let member: CastMember

    var body: some View {
        VStack(spacing: 6) {
            RemoteImage(url: member.profileURL)
                .frame(width: 70, height: 70)
                .clipShape(Circle())
                .overlay(Circle().strokeBorder(Color.primary.opacity(0.1), lineWidth: 0.5))

            Text(member.name)
                .font(.caption.weight(.semibold))
                .lineLimit(1)
                .frame(maxWidth: 84)

            Text(member.character)
                .font(.caption2)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .frame(maxWidth: 84)
        }
    }
}

#Preview {
    CastMemberView(member: CastMember(
        id: 10297,
        name: "Matthew McConaughey",
        character: "Cooper",
        profileURL: URL(string: "https://image.tmdb.org/t/p/w185/sY2mwpafcwqyYS1sOySu1MENDse.jpg"),
        order: 0
    ))
    .padding()
}
