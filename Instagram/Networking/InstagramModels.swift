import Foundation

// MARK: - Timeline / Feed (requires auth)

struct TimelineResponse: Decodable {
    let numResults: Int?
    let moreAvailable: Bool?
    let nextMaxId: String?
    let feedItems: [FeedItem]?

    enum CodingKeys: String, CodingKey {
        case numResults = "num_results"
        case moreAvailable = "more_available"
        case nextMaxId = "next_max_id"
        case feedItems = "feed_items"
    }
}

struct FeedItem: Decodable {
    let mediaOrAd: MediaItem?

    enum CodingKeys: String, CodingKey {
        case mediaOrAd = "media_or_ad"
    }
}

struct MediaItem: Decodable {
    let pk: Int64?
    let id: String?
    let mediaType: Int?
    let imageVersions2: ImageVersions?
    let user: APIUser?
    let caption: Caption?
    let likeCount: Int?
    let commentCount: Int?
    let location: APILocation?
    let takenAt: Int?

    enum CodingKeys: String, CodingKey {
        case pk, id
        case mediaType = "media_type"
        case imageVersions2 = "image_versions2"
        case user, caption
        case likeCount = "like_count"
        case commentCount = "comment_count"
        case location
        case takenAt = "taken_at"
    }
}

struct ImageVersions: Decodable {
    let candidates: [ImageCandidate]?
}

struct ImageCandidate: Decodable {
    let width: Int?
    let height: Int?
    let url: String?
}

struct APIUser: Decodable {
    let pk: Int64?
    let username: String?
    let fullName: String?
    let profilePicUrl: String?

    enum CodingKeys: String, CodingKey {
        case pk, username
        case fullName = "full_name"
        case profilePicUrl = "profile_pic_url"
    }
}

struct Caption: Decodable {
    let text: String?
    let user: APIUser?
}

struct APILocation: Decodable {
    let name: String?
    let city: String?
    let shortName: String?

    enum CodingKeys: String, CodingKey {
        case name, city
        case shortName = "short_name"
    }
}

// MARK: - Explore (requires auth)

struct ExploreResponse: Decodable {
    let sectionalItems: [SectionalItem]?
    let moreAvailable: Bool?
    let nextMaxId: String?

    enum CodingKeys: String, CodingKey {
        case sectionalItems = "sectional_items"
        case moreAvailable = "more_available"
        case nextMaxId = "next_max_id"
    }
}

struct SectionalItem: Decodable {
    let layoutContent: LayoutContent?
    let feedType: String?
    let exploreItemInfo: ExploreItemInfo?

    enum CodingKeys: String, CodingKey {
        case layoutContent = "layout_content"
        case feedType = "feed_type"
        case exploreItemInfo = "explore_item_info"
    }
}

struct ExploreItemInfo: Decodable {
    let numColumns: Int?
    let totalNumColumns: Int?
    let aspectRatio: Double?

    enum CodingKeys: String, CodingKey {
        case numColumns = "num_columns"
        case totalNumColumns = "total_num_columns"
        case aspectRatio = "aspect_ratio"
    }
}

struct LayoutContent: Decodable {
    let medias: [ExploreMediaWrapper]?
    let oneByTwoItem: ExploreMediaWrapper?
    let twoByTwoItem: ExploreMediaWrapper?
    let fillItems: [ExploreMediaWrapper]?

    enum CodingKeys: String, CodingKey {
        case medias
        case oneByTwoItem = "one_by_two_item"
        case twoByTwoItem = "two_by_two_item"
        case fillItems = "fill_items"
    }
}

struct ExploreMediaWrapper: Decodable {
    let media: MediaItem?
}

// MARK: - User Profile (web_profile_info - GraphQL style, works without auth)

struct UserProfileResponse: Decodable {
    let data: UserProfileData?
}

struct UserProfileData: Decodable {
    let user: GraphQLUser?
}

struct GraphQLUser: Decodable {
    let id: String?
    let username: String?
    let fullName: String?
    let biography: String?
    let externalUrl: String?
    let profilePicUrl: String?
    let profilePicUrlHd: String?
    let isPrivate: Bool?
    let isVerified: Bool?
    let edgeFollowedBy: EdgeCount?
    let edgeFollow: EdgeCount?
    let edgeOwnerToTimelineMedia: GraphQLMediaConnection?

    enum CodingKeys: String, CodingKey {
        case id, username, biography
        case fullName = "full_name"
        case externalUrl = "external_url"
        case profilePicUrl = "profile_pic_url"
        case profilePicUrlHd = "profile_pic_url_hd"
        case isPrivate = "is_private"
        case isVerified = "is_verified"
        case edgeFollowedBy = "edge_followed_by"
        case edgeFollow = "edge_follow"
        case edgeOwnerToTimelineMedia = "edge_owner_to_timeline_media"
    }
}

struct EdgeCount: Decodable {
    let count: Int?
}

struct GraphQLMediaConnection: Decodable {
    let count: Int?
    let pageInfo: GraphQLPageInfo?
    let edges: [GraphQLMediaEdge]?

    enum CodingKeys: String, CodingKey {
        case count, edges
        case pageInfo = "page_info"
    }
}

struct GraphQLPageInfo: Decodable {
    let hasNextPage: Bool?
    let endCursor: String?

    enum CodingKeys: String, CodingKey {
        case hasNextPage = "has_next_page"
        case endCursor = "end_cursor"
    }
}

struct GraphQLMediaEdge: Decodable {
    let node: GraphQLMediaNode?
}

struct GraphQLMediaNode: Decodable {
    let id: String?
    let shortcode: String?
    let typename: String?
    let isVideo: Bool?
    let displayUrl: String?
    let thumbnailSrc: String?
    let thumbnailResources: [ThumbnailResource]?
    let dimensions: Dimensions?
    let edgeLikedBy: EdgeCount?
    let edgeMediaPreviewLike: EdgeCount?
    let edgeMediaToComment: EdgeCount?
    let edgeMediaToCaption: GraphQLCaptionConnection?
    let takenAtTimestamp: Int?
    let location: GraphQLLocation?
    let owner: GraphQLOwner?
    let accessibilityCaption: String?

    enum CodingKeys: String, CodingKey {
        case id, shortcode, dimensions, location, owner
        case typename = "__typename"
        case isVideo = "is_video"
        case displayUrl = "display_url"
        case thumbnailSrc = "thumbnail_src"
        case thumbnailResources = "thumbnail_resources"
        case edgeLikedBy = "edge_liked_by"
        case edgeMediaPreviewLike = "edge_media_preview_like"
        case edgeMediaToComment = "edge_media_to_comment"
        case edgeMediaToCaption = "edge_media_to_caption"
        case takenAtTimestamp = "taken_at_timestamp"
        case accessibilityCaption = "accessibility_caption"
    }
}

struct ThumbnailResource: Decodable {
    let src: String?
    let configWidth: Int?
    let configHeight: Int?

    enum CodingKeys: String, CodingKey {
        case src
        case configWidth = "config_width"
        case configHeight = "config_height"
    }
}

struct Dimensions: Decodable {
    let width: Int?
    let height: Int?
}

struct GraphQLCaptionConnection: Decodable {
    let edges: [GraphQLCaptionEdge]?
}

struct GraphQLCaptionEdge: Decodable {
    let node: GraphQLCaptionNode?
}

struct GraphQLCaptionNode: Decodable {
    let text: String?
}

struct GraphQLLocation: Decodable {
    let name: String?
    let id: String?
}

struct GraphQLOwner: Decodable {
    let id: String?
    let username: String?
}

// MARK: - User Feed (v1, requires auth)

struct UserFeedResponse: Decodable {
    let items: [MediaItem]?
    let numResults: Int?
    let moreAvailable: Bool?
    let nextMaxId: String?

    enum CodingKeys: String, CodingKey {
        case items
        case numResults = "num_results"
        case moreAvailable = "more_available"
        case nextMaxId = "next_max_id"
    }
}

// MARK: - Comments (v1, requires auth)

struct CommentsResponse: Decodable {
    let comments: [APIComment]?
    let commentCount: Int?
    let hasMoreComments: Bool?
    let nextMinId: String?

    enum CodingKeys: String, CodingKey {
        case comments
        case commentCount = "comment_count"
        case hasMoreComments = "has_more_comments"
        case nextMinId = "next_min_id"
    }
}

struct APIComment: Decodable {
    let pk: Int64?
    let text: String?
    let createdAt: Int?
    let user: APIUser?

    enum CodingKeys: String, CodingKey {
        case pk, text, user
        case createdAt = "created_at"
    }
}
