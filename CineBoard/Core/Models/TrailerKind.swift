import Foundation

enum TrailerKind: String, Hashable {
    case trailer = "Trailer"
    case teaser = "Teaser"
    case clip = "Clip"
    case behindTheScenes = "Behind the Scenes"
    case featurette = "Featurette"
    case other
}
