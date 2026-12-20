import { themes as prismThemes } from "prism-react-renderer";
import type { Config } from "@docusaurus/types";
import type * as Preset from "@docusaurus/preset-classic";
import {
  IS_UNRELEASED,
  RELEASE_NOTICE,
  RELEASE_NOTICE_LINK,
  RELEASED_DOCS_URL,
} from "./src/release";

const GENERATED_DOCS = /^(api\/|heos\/|api-reference\.md$|heos-reference\.md$)/;
const copyrightYear = new Date().getFullYear();

const config: Config = {
  title: "Epic Online Services Godot",
  tagline: "Easiest way to use Epic Online Services in Godot 4.2+",
  favicon: "img/favicon.ico",

  url: "https://3ddelano.github.io",
  baseUrl: "/epic-online-services-godot/",

  organizationName: "3ddelano",
  projectName: "epic-online-services-godot",
  deploymentBranch: "gh-pages",

  trailingSlash: false,
  customFields: { copyrightYear },

  onBrokenLinks: "throw",
  onBrokenAnchors: "throw",

  markdown: {
    hooks: {
      onBrokenMarkdownLinks: "warn",
    },
  },

  i18n: {
    defaultLocale: "en",
    locales: ["en"],
  },

  presets: [
    [
      "classic",
      {
        docs: {
          sidebarPath: "./sidebars.ts",
          editUrl: ({ docPath }) =>
            GENERATED_DOCS.test(docPath)
              ? undefined
              : `https://github.com/3ddelano/epic-online-services-godot/tree/main/docs/docs/${docPath}`,
        },
        theme: {
          customCss: "./src/css/custom.css",
        },
      } satisfies Preset.Options,
    ],
  ],

  themeConfig: {
    ...(IS_UNRELEASED && {
      announcementBar: {
        id: "unreleased-docs",
        content: `${RELEASE_NOTICE} <a href="${RELEASED_DOCS_URL}" target="_blank" rel="noopener noreferrer">${RELEASE_NOTICE_LINK}</a>.`,
        backgroundColor: "#172554",
        textColor: "#e5e7eb",
        isCloseable: false,
      },
    }),
    colorMode: {
      defaultMode: "dark",
      disableSwitch: true,
      respectPrefersColorScheme: false,
    },
    image: "img/og-image.jpg",
    navbar: {
      title: "Epic Online Services Godot",
      logo: {
        alt: "EOSG Logo",
        src: "img/eosg-logo.svg",
      },
      items: [
        {
          type: "docSidebar",
          sidebarId: "docsSidebar",
          position: "left",
          label: "Docs",
        },
        {
          to: "showcase",
          position: "left",
          label: "Showcase",
        },
        {
          href: "https://github.com/3ddelano/epic-online-services-godot",
          label: "GitHub",
          position: "right",
        },
      ],
    },
    footer: {
      style: "dark",
      links: [
        {
          title: "Docs",
          items: [
            {
              label: "Docs",
              to: "/docs/introduction",
            },
          ],
        },
        {
          title: "Community",
          items: [
            {
              label: "Discord",
              href: "https://discord.gg/FZY9TqW",
            },
          ],
        },
        {
          title: "More",
          items: [
            {
              label: "GitHub",
              href: "https://github.com/3ddelano/epic-online-services-godot",
            },
            {
              label: "Sponsor",
              href: "https://github.com/sponsors/3ddelano",
            },
          ],
        },
      ],
      copyright: `Copyright © ${copyrightYear} Delano Lourenco`,
    },
    prism: {
      theme: prismThemes.github,
      darkTheme: prismThemes.dracula,
      additionalLanguages: ["gdscript", "gradle", "java"],
    },
  } satisfies Preset.ThemeConfig,

  themes: [
    [
      "@easyops-cn/docusaurus-search-local",
      {
        hashed: true,
        indexBlog: false,
        indexPages: false,
        docsRouteBasePath: "docs",
        highlightSearchTermsOnTargetPage: true,
        explicitSearchResultPath: true,
      },
    ],
  ],
};

export default config;
