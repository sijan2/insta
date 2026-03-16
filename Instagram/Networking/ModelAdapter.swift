import UIKit

struct ModelAdapter {

    static func feedPost(from media: MediaItem) -> PlaceholderData.FeedPost? {
        // Only photos (mediaType == 1)
        guard media.mediaType == 1 else { return nil }

        let photoURL = bestImageURL(from: media.imageVersions2?.candidates, targetWidth: 640)
        let avatarURL = media.user?.profilePicUrl

        return PlaceholderData.FeedPost(
            username: media.user?.username ?? "unknown",
            avatarColor: .lightGray,
            photoColor: .lightGray,
            caption: media.caption?.text ?? "",
            likesCount: media.likeCount ?? 0,
            commentsCount: media.commentCount ?? 0,
            timeAgo: timeAgo(from: media.takenAt ?? 0),
            location: media.location?.name,
            id: media.id,
            userId: media.user?.pk,
            avatarURL: avatarURL,
            photoURL: photoURL,
            mediaId: media.pk != nil ? String(media.pk!) : media.id
        )
    }

    static func userProfile(from user: GraphQLUser) -> PlaceholderData.UserProfile {
        return PlaceholderData.UserProfile(
            username: user.username ?? "unknown",
            displayName: user.fullName ?? user.username ?? "unknown",
            bio: user.biography ?? "",
            website: user.externalUrl ?? "",
            postsCount: user.edgeOwnerToTimelineMedia?.count ?? 0,
            followersCount: user.edgeFollowedBy?.count ?? 0,
            followingCount: user.edgeFollow?.count ?? 0,
            avatarColor: .lightGray,
            userId: Int64(user.id ?? ""),
            avatarURL: user.profilePicUrl
        )
    }

    static func bestImageURL(from candidates: [ImageCandidate]?, targetWidth: Int = 640) -> String? {
        guard let candidates = candidates, !candidates.isEmpty else { return nil }
        // Pick the candidate closest to target width
        let sorted = candidates.sorted { a, b in
            let diffA = abs((a.width ?? 0) - targetWidth)
            let diffB = abs((b.width ?? 0) - targetWidth)
            return diffA < diffB
        }
        return sorted.first?.url
    }

    static func timeAgo(from unixTimestamp: Int) -> String {
        guard unixTimestamp > 0 else { return "" }
        let date = Date(timeIntervalSince1970: TimeInterval(unixTimestamp))
        let interval = Date().timeIntervalSince(date)

        if interval < 60 { return "now" }
        if interval < 3600 { return "\(Int(interval / 60))m" }
        if interval < 86400 { return "\(Int(interval / 3600))h" }
        if interval < 604800 { return "\(Int(interval / 86400))d" }
        return "\(Int(interval / 604800))w"
    }
}
