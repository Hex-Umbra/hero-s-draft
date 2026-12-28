/// Le bloc `portal` d'un lieu fabriqué, exigé de tout lieu (biomes, vague 6,
/// W12), [extra] fusionné par-dessus ; une clé nulle en est retirée.
Map<String, dynamic> testPortal([Map<String, dynamic> extra = const {}]) => {
      for (final MapEntry(:key, :value) in {
        'light': '#d6e284',
        'shade': '#183a38',
        'edges': {
          for (final edge in ['left', 'right', 'crack'])
            edge: [for (var i = 0; i < 20; i++) i.isEven ? 0.25 : -0.25],
        },
        'shards': [
          [4.25, 1.6, '#12302f', 3, 0.2, 2.4],
        ],
        ...extra,
      }.entries)
        key: ?value,
    };
