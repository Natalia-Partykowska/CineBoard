import Foundation

/// Fixture data for `MockMoviesAPI`.
enum MockFixtures {

    // Genres (TMDB-standard ids, English names)

    static let genres: [Genre] = [
        Genre(id: 28, name: "Action"),
        Genre(id: 12, name: "Adventure"),
        Genre(id: 16, name: "Animation"),
        Genre(id: 35, name: "Comedy"),
        Genre(id: 80, name: "Crime"),
        Genre(id: 99, name: "Documentary"),
        Genre(id: 18, name: "Drama"),
        Genre(id: 10751, name: "Family"),
        Genre(id: 14, name: "Fantasy"),
        Genre(id: 36, name: "History"),
        Genre(id: 27, name: "Horror"),
        Genre(id: 10402, name: "Music"),
        Genre(id: 9648, name: "Mystery"),
        Genre(id: 10749, name: "Romance"),
        Genre(id: 878, name: "Science Fiction"),
        Genre(id: 10770, name: "TV Movie"),
        Genre(id: 53, name: "Thriller"),
        Genre(id: 10752, name: "War"),
        Genre(id: 37, name: "Western")
    ]

    // Movies (12 famous fixtures spanning multiple genres)

    static let movies: [Movie] = [
        Movie(
            id: 1001,
            title: "Inception",
            originalTitle: "Inception",
            overview: "A thief who steals corporate secrets through dream-sharing technology is given the inverse task of planting an idea into the mind of a C.E.O.",
            posterURL: URL(string: "https://image.tmdb.org/t/p/w500/oYuLEt3zVCKq57qu2F8dT7NIa6f.jpg"),
            backdropURL: URL(string: "https://image.tmdb.org/t/p/w1280/s3TBrRGB1iav7gFOCNx3H31MoES.jpg"),
            releaseDate: date("2010-07-16"),
            releaseYear: 2010,
            rating: 8.4,
            voteCount: 36123,
            genreIds: [28, 878],
            originalLanguage: "en"
        ),
        Movie(
            id: 1002,
            title: "The Dark Knight",
            originalTitle: "The Dark Knight",
            overview: "Batman raises the stakes in his war on crime, but when the Joker emerges from the underworld, he wreaks havoc and chaos on the people of Gotham.",
            posterURL: URL(string: "https://image.tmdb.org/t/p/w500/qJ2tW6WMUDux911r6m7haRef0WH.jpg"),
            backdropURL: URL(string: "https://image.tmdb.org/t/p/w1280/hkBaDkMWbLaf8B1lsWsKX7Ew3Xq.jpg"),
            releaseDate: date("2008-07-18"),
            releaseYear: 2008,
            rating: 8.5,
            voteCount: 32014,
            genreIds: [28, 80],
            originalLanguage: "en"
        ),
        Movie(
            id: 1003,
            title: "Interstellar",
            originalTitle: "Interstellar",
            overview: "A team of explorers travels through a wormhole in space in an attempt to ensure humanity's survival as Earth becomes uninhabitable.",
            posterURL: URL(string: "https://image.tmdb.org/t/p/w500/gEU2QniE6E77NI6lCU6MxlNBvIx.jpg"),
            backdropURL: URL(string: "https://image.tmdb.org/t/p/w1280/pbrkL804c8yAv3zBZR4QPWZAAn8.jpg"),
            releaseDate: date("2014-11-07"),
            releaseYear: 2014,
            rating: 8.5,
            voteCount: 35987,
            genreIds: [878, 12],
            originalLanguage: "en"
        ),
        Movie(
            id: 1004,
            title: "The Matrix",
            originalTitle: "The Matrix",
            overview: "A computer hacker learns from mysterious rebels about the true nature of his reality and his role in the war against its controllers.",
            posterURL: URL(string: "https://image.tmdb.org/t/p/w500/f89U3ADr1oiB1s9GkdPOEpXUk5H.jpg"),
            backdropURL: URL(string: "https://image.tmdb.org/t/p/w1280/fNG7i7RqMErkcqhohV2a6cV1Ehy.jpg"),
            releaseDate: date("1999-03-31"),
            releaseYear: 1999,
            rating: 8.2,
            voteCount: 25612,
            genreIds: [28, 878],
            originalLanguage: "en"
        ),
        Movie(
            id: 1005,
            title: "Forrest Gump",
            originalTitle: "Forrest Gump",
            overview: "The presidencies of Kennedy and Johnson, the Vietnam War, the Watergate scandal, and other historical events unfold from the perspective of an Alabama man with an IQ of 75.",
            posterURL: URL(string: "https://image.tmdb.org/t/p/w500/arw2vcBveWOVZr6pxd9XTd1TdQa.jpg"),
            backdropURL: URL(string: "https://image.tmdb.org/t/p/w1280/yE5d3BUhE8hCnkMUJOo1QDoOGNz.jpg"),
            releaseDate: date("1994-07-06"),
            releaseYear: 1994,
            rating: 8.5,
            voteCount: 27045,
            genreIds: [18, 10749, 35],
            originalLanguage: "en"
        ),
        Movie(
            id: 1006,
            title: "The Shining",
            originalTitle: "The Shining",
            overview: "A family heads to an isolated hotel for the winter where a sinister presence influences the father into violence, while his psychic son sees horrific forebodings from both past and future.",
            posterURL: URL(string: "https://image.tmdb.org/t/p/w500/b6ko0IKC8MdYBBPkkA1aBPLe2yz.jpg"),
            backdropURL: nil,
            releaseDate: date("1980-05-23"),
            releaseYear: 1980,
            rating: 8.2,
            voteCount: 17832,
            genreIds: [27, 53],
            originalLanguage: "en"
        ),
        Movie(
            id: 1007,
            title: "Pulp Fiction",
            originalTitle: "Pulp Fiction",
            overview: "The lives of two mob hitmen, a boxer, a gangster and his wife, and a pair of diner bandits intertwine in four tales of violence and redemption.",
            posterURL: URL(string: "https://image.tmdb.org/t/p/w500/d5iIlFn5s0ImszYzBPb8JPIfbXD.jpg"),
            backdropURL: nil,
            releaseDate: date("1994-10-14"),
            releaseYear: 1994,
            rating: 8.5,
            voteCount: 27319,
            genreIds: [80, 18],
            originalLanguage: "en"
        ),
        Movie(
            id: 1008,
            title: "The Lord of the Rings: The Fellowship of the Ring",
            originalTitle: "The Lord of the Rings: The Fellowship of the Ring",
            overview: "A meek Hobbit from the Shire and eight companions set out on a journey to destroy the powerful One Ring and save Middle-earth from the Dark Lord Sauron.",
            posterURL: URL(string: "https://image.tmdb.org/t/p/w500/6oom5QYQ2yQTMJIbnvbkBL9cHo6.jpg"),
            backdropURL: URL(string: "https://image.tmdb.org/t/p/w1280/vRQnzOn4HjIMX4LBq9nHhFXbsSu.jpg"),
            releaseDate: date("2001-12-19"),
            releaseYear: 2001,
            rating: 8.4,
            voteCount: 24551,
            genreIds: [12, 14],
            originalLanguage: "en"
        ),
        Movie(
            id: 1009,
            title: "Spirited Away",
            originalTitle: "千と千尋の神隠し",
            overview: "During her family's move to the suburbs, a sullen 10-year-old girl wanders into a world ruled by gods, witches, and spirits, and where humans are changed into beasts.",
            posterURL: URL(string: "https://image.tmdb.org/t/p/w500/39wmItIWsg5sZMyRUHLkWBcuVCM.jpg"),
            backdropURL: URL(string: "https://image.tmdb.org/t/p/w1280/yT3jeqM4dXVqYZdvHQ3JxlOhi6X.jpg"),
            releaseDate: date("2001-07-20"),
            releaseYear: 2001,
            rating: 8.5,
            voteCount: 16284,
            genreIds: [16, 10751, 14],
            originalLanguage: "ja"
        ),
        Movie(
            id: 1010,
            title: "Parasite",
            originalTitle: "기생충",
            overview: "Greed and class discrimination threaten the newly formed symbiotic relationship between the wealthy Park family and the destitute Kim clan.",
            posterURL: URL(string: "https://image.tmdb.org/t/p/w500/7IiTTgloJzvGI1TAYymCfbfl3vT.jpg"),
            backdropURL: URL(string: "https://image.tmdb.org/t/p/w1280/TU9NIjwzjoKPwQHoHshkFcQUCG.jpg"),
            releaseDate: date("2019-05-30"),
            releaseYear: 2019,
            rating: 8.5,
            voteCount: 17421,
            genreIds: [18, 53],
            originalLanguage: "ko"
        ),
        Movie(
            id: 1011,
            title: "La La Land",
            originalTitle: "La La Land",
            overview: "While navigating their careers in Los Angeles, a pianist and an actress fall in love while attempting to reconcile their aspirations for the future.",
            posterURL: URL(string: "https://image.tmdb.org/t/p/w500/uDO8zWDhfWwoFdKS4fzkUJt0Rf0.jpg"),
            backdropURL: URL(string: "https://image.tmdb.org/t/p/w1280/fp6X6yhgcxzxCpmM0EVC6V9B8XB.jpg"),
            releaseDate: date("2016-12-09"),
            releaseYear: 2016,
            rating: 7.9,
            voteCount: 16092,
            genreIds: [10402, 10749],
            originalLanguage: "en"
        ),
        Movie(
            id: 1012,
            title: "Once Upon a Time in the West",
            originalTitle: "C'era una volta il West",
            overview: "A mysterious stranger with a harmonica joins forces with a notorious desperado to protect a beautiful widow from a ruthless assassin working for the railroad.",
            posterURL: nil,
            backdropURL: nil,
            releaseDate: date("1968-12-21"),
            releaseYear: 1968,
            rating: 8.3,
            voteCount: 4118,
            genreIds: [37, 28],
            originalLanguage: "it"
        )
    ]

    // MovieDetail (2 fully-built fixtures for the detail screen)

    static let detailFixtures: [Int: MovieDetail] = [
        1003: MovieDetail(
            id: 1003,
            title: "Interstellar",
            originalTitle: "Interstellar",
            tagline: "Mankind was born on Earth. It was never meant to die here.",
            overview: "In Earth's future, a global crop blight and second Dust Bowl are slowly rendering the planet uninhabitable. Professor Brand, a brilliant NASA physicist, is working on plans to save mankind by transporting Earth's population to a new home via a wormhole. Cooper, an ex-pilot turned farmer, is recruited to pilot a craft through the wormhole and find a habitable world for humanity's survival.",
            status: .released,
            releaseDate: date("2014-11-07"),
            releaseYear: 2014,
            runtime: .seconds(169 * 60),
            runtimeMinutes: 169,
            originalLanguage: "en",
            posterURL: URL(string: "https://image.tmdb.org/t/p/w500/gEU2QniE6E77NI6lCU6MxlNBvIx.jpg"),
            backdropURL: URL(string: "https://image.tmdb.org/t/p/w1280/pbrkL804c8yAv3zBZR4QPWZAAn8.jpg"),
            rating: 8.5,
            voteCount: 35987,
            homepage: URL(string: "https://www.interstellarmovie.net/"),
            imdbId: "tt0816692",
            genres: [
                Genre(id: 878, name: "Science Fiction"),
                Genre(id: 12, name: "Adventure")
            ],
            cast: [
                CastMember(id: 10297, name: "Matthew McConaughey", character: "Cooper",
                           profileURL: URL(string: "https://image.tmdb.org/t/p/w185/sY2mwpafcwqyYS1sOySu1MENDse.jpg"), order: 0),
                CastMember(id: 1213, name: "Anne Hathaway", character: "Amelia Brand",
                           profileURL: URL(string: "https://image.tmdb.org/t/p/w185/tLelKoPNiyJCSEtQTz1FGv4TLGc.jpg"), order: 1),
                CastMember(id: 1979, name: "Jessica Chastain", character: "Murph",
                           profileURL: nil, order: 2),
                CastMember(id: 591, name: "Michael Caine", character: "Professor Brand", profileURL: nil, order: 3),
                CastMember(id: 1896, name: "Casey Affleck", character: "Tom", profileURL: nil, order: 4),
                CastMember(id: 9640, name: "John Lithgow", character: "Donald", profileURL: nil, order: 5)
            ],
            trailer: Trailer(
                id: "533ec6a9c3a3686a4d0017f9",
                youtubeKey: "zSWdZVtXT7E",
                title: "Interstellar — Official Trailer",
                kind: .trailer,
                isOfficial: true,
                publishedAt: date("2014-05-16"),
                thumbnailURL: URL(string: "https://i.ytimg.com/vi/zSWdZVtXT7E/hqdefault.jpg")
            ),
            allTrailers: [
                Trailer(id: "533ec6a9c3a3686a4d0017f9",
                        youtubeKey: "zSWdZVtXT7E",
                        title: "Interstellar — Official Trailer",
                        kind: .trailer, isOfficial: true,
                        publishedAt: date("2014-05-16"),
                        thumbnailURL: URL(string: "https://i.ytimg.com/vi/zSWdZVtXT7E/hqdefault.jpg"))
            ],
            watchAvailability: WatchAvailability(
                region: "US",
                tmdbLink: URL(string: "https://www.themoviedb.org/movie/157336/watch?locale=US"),
                streaming: [
                    WatchProvider(id: 8, name: "Netflix",
                                  logoURL: URL(string: "https://image.tmdb.org/t/p/original/t2yyOv40HZeVlLjYsCsPHnWLk4W.jpg"),
                                  displayPriority: 1),
                    WatchProvider(id: 9, name: "Amazon Prime Video",
                                  logoURL: URL(string: "https://image.tmdb.org/t/p/original/68MNrwlkpF7WnmNPXLah69CR5cb.jpg"),
                                  displayPriority: 2)
                ],
                rent: [
                    WatchProvider(id: 2, name: "Apple TV",
                                  logoURL: URL(string: "https://image.tmdb.org/t/p/original/peURlLlr8jggOwK53fJ5wdQl05y.jpg"),
                                  displayPriority: 3)
                ],
                buy: [
                    WatchProvider(id: 3, name: "Google Play Movies",
                                  logoURL: URL(string: "https://image.tmdb.org/t/p/original/tbEdFQDwx5LEVr8WpSeXQSIirVq.jpg"),
                                  displayPriority: 4)
                ]
            )
        ),
        1008: MovieDetail(
            id: 1008,
            title: "The Lord of the Rings: The Fellowship of the Ring",
            originalTitle: "The Lord of the Rings: The Fellowship of the Ring",
            tagline: "One ring to rule them all.",
            overview: "Young hobbit Frodo Baggins, after inheriting a mysterious ring from his uncle Bilbo, must leave his home in order to keep it from falling into the hands of its evil creator. Along the way, a fellowship is formed of a Wizard, an Elf, a Dwarf, two Men, and three other Hobbits to help destroy the Ring in the only place where it can be destroyed: the fires of Mount Doom.",
            status: .released,
            releaseDate: date("2001-12-19"),
            releaseYear: 2001,
            runtime: .seconds(178 * 60),
            runtimeMinutes: 178,
            originalLanguage: "en",
            posterURL: URL(string: "https://image.tmdb.org/t/p/w500/6oom5QYQ2yQTMJIbnvbkBL9cHo6.jpg"),
            backdropURL: URL(string: "https://image.tmdb.org/t/p/w1280/vRQnzOn4HjIMX4LBq9nHhFXbsSu.jpg"),
            rating: 8.4,
            voteCount: 24551,
            homepage: URL(string: "https://www.lordoftherings.net/"),
            imdbId: "tt0120737",
            genres: [
                Genre(id: 12, name: "Adventure"),
                Genre(id: 14, name: "Fantasy")
            ],
            cast: [
                CastMember(id: 1327, name: "Ian McKellen", character: "Gandalf",
                           profileURL: URL(string: "https://image.tmdb.org/t/p/w185/coRmhRDvNp5b0E7tCBxk9bWaPgY.jpg"), order: 0),
                CastMember(id: 109, name: "Elijah Wood", character: "Frodo Baggins",
                           profileURL: URL(string: "https://image.tmdb.org/t/p/w185/eUcqLAlBkS7wjf5j4juZv5RM2tk.jpg"), order: 1),
                CastMember(id: 1328, name: "Viggo Mortensen", character: "Aragorn", profileURL: nil, order: 2),
                CastMember(id: 110, name: "Sean Astin", character: "Samwise Gamgee", profileURL: nil, order: 3),
                CastMember(id: 114, name: "Orlando Bloom", character: "Legolas", profileURL: nil, order: 4)
            ],
            trailer: Trailer(
                id: "642fc31a9a3d9a002a8db5e7",
                youtubeKey: "V75dMMIW2B4",
                title: "The Lord of the Rings: The Fellowship of the Ring — Official Trailer",
                kind: .trailer, isOfficial: true,
                publishedAt: date("2001-10-12"),
                thumbnailURL: URL(string: "https://i.ytimg.com/vi/V75dMMIW2B4/hqdefault.jpg")
            ),
            allTrailers: [
                Trailer(id: "642fc31a9a3d9a002a8db5e7",
                        youtubeKey: "V75dMMIW2B4",
                        title: "The Lord of the Rings: The Fellowship of the Ring — Official Trailer",
                        kind: .trailer, isOfficial: true,
                        publishedAt: date("2001-10-12"),
                        thumbnailURL: URL(string: "https://i.ytimg.com/vi/V75dMMIW2B4/hqdefault.jpg"))
            ],
            watchAvailability: WatchAvailability(
                region: "US",
                tmdbLink: URL(string: "https://www.themoviedb.org/movie/120/watch?locale=US"),
                streaming: [
                    WatchProvider(id: 384, name: "HBO Max",
                                  logoURL: URL(string: "https://image.tmdb.org/t/p/original/jVjmuk1Yq0sFW6jHcQwQ86ZQOOq.jpg"),
                                  displayPriority: 1)
                ],
                rent: [],
                buy: []
            )
        )
    ]

    // Synthesizer for movies without a pre-built detail

    /// Lets the UI navigate from any list cell to a populated detail screen:
    /// any movie summary can be promoted to a "rich" MovieDetail. Cast /
    /// trailer / providers are reused, only the surface fields change.
    static func synthesizeDetail(from movie: Movie) -> MovieDetail {
        let referenceCast: [CastMember] = [
            CastMember(id: 10297, name: "Matthew McConaughey", character: "Lead",
                       profileURL: URL(string: "https://image.tmdb.org/t/p/w185/sY2mwpafcwqyYS1sOySu1MENDse.jpg"), order: 0),
            CastMember(id: 1213, name: "Anne Hathaway", character: "Stranger",
                       profileURL: nil, order: 1),
            CastMember(id: 1979, name: "Jessica Chastain", character: "Antagonist",
                       profileURL: nil, order: 2),
            CastMember(id: 591, name: "Michael Caine", character: "Ally",
                       profileURL: nil, order: 3),
            CastMember(id: 1896, name: "Casey Affleck", character: "Mentor",
                       profileURL: nil, order: 4)
        ]
        let trailer = Trailer(
            id: "synth-\(movie.id)",
            youtubeKey: "YoHD9XEInc0",
            title: "\(movie.title) — Trailer",
            kind: .trailer, isOfficial: true,
            publishedAt: movie.releaseDate,
            thumbnailURL: URL(string: "https://i.ytimg.com/vi/YoHD9XEInc0/hqdefault.jpg")
        )
        return MovieDetail(
            id: movie.id,
            title: movie.title,
            originalTitle: movie.originalTitle,
            tagline: nil,
            overview: movie.overview,
            status: .released,
            releaseDate: movie.releaseDate,
            releaseYear: movie.releaseYear,
            runtime: .seconds(110 * 60),
            runtimeMinutes: 110,
            originalLanguage: movie.originalLanguage,
            posterURL: movie.posterURL,
            backdropURL: movie.backdropURL,
            rating: movie.rating,
            voteCount: movie.voteCount,
            homepage: nil,
            imdbId: nil,
            genres: movie.genreIds.compactMap { gid in genres.first { $0.id == gid } },
            cast: referenceCast,
            trailer: trailer,
            allTrailers: [trailer],
            watchAvailability: WatchAvailability(
                region: "US",
                tmdbLink: nil,
                streaming: [
                    WatchProvider(id: 8, name: "Netflix", logoURL: nil, displayPriority: 1)
                ],
                rent: [],
                buy: []
            )
        )
    }
}

/// Helper: parse an ISO-8601 date literal into a `Date`. Fixtures use this.
private func date(_ string: String) -> Date? {
    let formatter = DateFormatter()
    formatter.calendar = Calendar(identifier: .gregorian)
    formatter.locale = Locale(identifier: "en_US_POSIX")
    formatter.timeZone = TimeZone(secondsFromGMT: 0)
    formatter.dateFormat = "yyyy-MM-dd"
    return formatter.date(from: string)
}
