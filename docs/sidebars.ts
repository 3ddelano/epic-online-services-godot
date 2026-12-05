import type { SidebarsConfig } from '@docusaurus/plugin-content-docs';
import reference from './reference-sidebar.json';

type Items = Extract<SidebarsConfig[string], unknown[]>;

const sidebars: SidebarsConfig = {
  docsSidebar: [
    {
      type: 'category',
      label: 'Getting started',
      items: ['introduction', 'installation', 'getting-started', 'sample-project', 'glossary'],
      collapsed: false
    },
    {
      type: 'category',
      label: 'Guides',
      items: [
        'topics/initialization',
        'topics/authentication',
        'topics/external-logins',
        'topics/error-handling',
        'topics/logging',
        'topics/lobbies',
        'topics/multiplayer',
        'topics/sessions',
        'topics/dedicated-servers',
        'topics/cloud-saves',
        'topics/achievements',
        'topics/stats-and-leaderboards',
        'topics/friends',
        'topics/presence',
        'topics/overlay',
        'topics/store',
        'topics/low-level-features',
        'topics/csharp',
        'topics/exporting',
        'topics/troubleshooting',
      ],
      collapsed: false
    },
    {
      type: 'category',
      label: 'Reference',
      items: [
        {
          type: 'category',
          label: 'High-level API reference',
          link: { type: 'doc', id: 'heos-reference' },
          items: reference.heos as Items,
          collapsed: true
        },
        {
          type: 'category',
          label: 'Low-level API reference',
          link: { type: 'doc', id: 'api-reference' },
          items: reference.api as Items,
          collapsed: true
        },
        'update-guide',
      ],
      collapsed: false
    },
  ],
};

export default sidebars;
