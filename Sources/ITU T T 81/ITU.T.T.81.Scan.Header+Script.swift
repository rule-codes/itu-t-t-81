extension ITU.T.T.`81`.Scan.Header {
    public static func script(for components: [ITU.T.T.`81`.Frame.Component]) -> [Self] {
        let selected = components.map { component in
            ITU.T.T.`81`.Scan.Component(
                identifier: component.identifier,
                dc: component.destination,
                ac: component.destination
            )
        }
        let groups = components.areInterleaved ? [selected] : selected.map { [$0] }
        return groups.map { Self(unchecked: $0, first: 0, last: 0, high: 0, low: 1) }
            + selected.map { Self(unchecked: [$0], first: 1, last: 5, high: 0, low: 2) }
            + selected.map { Self(unchecked: [$0], first: 6, last: 63, high: 0, low: 2) }
            + selected.map { Self(unchecked: [$0], first: 1, last: 63, high: 2, low: 1) }
            + groups.map { Self(unchecked: $0, first: 0, last: 0, high: 1, low: 0) }
            + selected.map { Self(unchecked: [$0], first: 1, last: 63, high: 1, low: 0) }
    }

    static func sequence(for components: [ITU.T.T.`81`.Frame.Component]) -> [Self] {
        let selected = components.map { component in
            ITU.T.T.`81`.Scan.Component(
                identifier: component.identifier,
                dc: component.destination,
                ac: component.destination
            )
        }
        let groups = components.areInterleaved ? [selected] : selected.map { [$0] }
        return groups.map { Self(unchecked: $0, first: 0, last: 63, high: 0, low: 0) }
    }
}

extension [ITU.T.T.`81`.Frame.Component] {
    var areInterleaved: Bool {
        count == 1 || (2...4).contains(count) && reduce(0) { $0 &+ $1.blocks } <= 10
    }
}
