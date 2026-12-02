import type { SidebarsConfig } from '@docusaurus/plugin-content-docs';

const sidebars: SidebarsConfig = {
  docsSidebar: [
    'introduction',
    'installation',
    'update-guide',
    'sample-project',
    {
      type: 'category',
      label: 'Topics',
      items: ['topics/initialization', 'topics/authentication', 'topics/csharp'],
      collapsed: false
    },
  ],
};

export default sidebars;
