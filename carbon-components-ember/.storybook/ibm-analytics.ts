// IBM's Tealium/GA setup (ibm-common.js), shared by the manager
// (index.html) and the preview (iframe.html) through `managerHead` and
// `previewHead` in main.ts. The values match other Carbon Storybooks
// (@carbon/react, carbon-components-vue, carbon-components-angular).

const IBM_COMMON_SRC = 'https://1.www.s81c.com/common/stats/ibm-common.js';

// IBM's legal links, as in the other Carbon Storybooks, in a row under
// Storybook. ibm-common.js asks about cookies once, and the footer's "Cookie
// Preferences" asks again.
const FOOTER = `
  <style>
    body {
      display: flex;
      flex-direction: column;
    }
    #root {
      flex: 1;
      min-height: 0;
    }
    #root > div {
      height: 100%;
    }
    /* As Carbon React's, which has an older version: Gray 90, and no logo or
       room for it. The line on top goes from edge to edge. */
    c4d-footer {
      background-color: #262626;
      border-top: 1px solid #393939;
      padding: 0;
    }
    c4d-legal-nav::part(legal-nav-list-container),
    c4d-legal-nav::part(legal-nav-list) {
      border: 0;
    }
    c4d-footer-logo {
      display: none;
    }
    /* On a phone too, where it would be a list a third of the screen high,
       the links stay in a row, which scrolls. */
    c4d-legal-nav::part(legal-nav-list) {
      display: flex;
      overflow-x: auto;
      padding: 0 1rem;
      scrollbar-width: none;
    }
    c4d-legal-nav-item,
    c4d-legal-nav-cookie-preferences-placeholder {
      display: flex;
      flex: none;
      align-items: center;
      height: 3rem;
      padding: 0;
    }
  </style>
  <script
    type="module"
    src="https://1.www.s81c.com/common/carbon-for-ibm-dotcom/tag/latest/footer.min.js"
  ></script>
  <script type="module">
    const footer = document.createElement('footer');
    footer.innerHTML =
      '<c4d-footer-container disable-locale-button="true" size="micro"></c4d-footer-container>';
    document.body.append(footer);
  </script>
`;

/**
 * The head markup that loads `ibm-common.js` on each page.
 *
 * @param siteName - the `_ibmAnalytics.settings.name` for this Storybook
 */
export function getIbmAnalyticsHeads(siteName: string) {
  const ibmAnalytics = {
    settings: {
      name: siteName,
      isSpa: true,
      tealiumProfileName: 'ibm-web-app',
    },
    onLoad: [['ibmStats.pageview', []]],
  };

  const digitalData = {
    page: {
      pageInfo: {
        ibm: {
          siteId: `IBM_${siteName}`,
        },
      },
      category: {
        primaryCategory: 'PC100',
      },
    },
  };

  const setGlobals = `
    window._ibmAnalytics = ${JSON.stringify(ibmAnalytics)};
    window.digitalData = ${JSON.stringify(digitalData)};
  `;

  // The manager is always the top-level window, so it sets the globals and
  // loads ibm-common.js with a static script tag.
  const managerAnalyticsHead = `
    <script type="text/javascript">${setGlobals}</script>
    <script src="${IBM_COMMON_SRC}" type="text/javascript" async="async"></script>
    ${FOOTER}
  `;

  // The preview loads ibm-common.js only when opened on its own: inside the
  // manager, the manager has already loaded it. Not in automated browsers,
  // where its "Your privacy choices" control fails the axe check
  // (carbon-design-system/carbon#24052).
  const previewAnalyticsHead = `
    <script type="text/javascript">
      if (window.self === window.top && !navigator.webdriver) {${setGlobals}
        var ibmCommonScript = document.createElement('script');
        ibmCommonScript.type = 'text/javascript';
        ibmCommonScript.async = true;
        ibmCommonScript.src = '${IBM_COMMON_SRC}';
        document.head.appendChild(ibmCommonScript);
      }
    </script>
  `;

  return { managerAnalyticsHead, previewAnalyticsHead };
}
