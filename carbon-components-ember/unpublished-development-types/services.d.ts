import type ChatSessionService from '../src/services/ai-chat-session.ts';
import type FeatureFlagsService from '../src/services/feature-flags.ts';
import type I18nService from '../src/services/i18n.ts';
import type LayersService from '../src/services/layers.ts';
import type NotificationService from '../src/services/notifications.ts';
import type ThemeService from '../src/services/theme.ts';

// The addon's services are re-exported into the app tree under `carbon/`,
// so they're injected as e.g. `@service('carbon.notifications')`.
declare module '@ember/service' {
  interface Registry {
    'carbon.ai-chat-session': ChatSessionService;
    'carbon.feature-flags': FeatureFlagsService;
    'carbon.i18n': I18nService;
    'carbon.layers': LayersService;
    'carbon.notifications': NotificationService;
    'carbon.theme': ThemeService;
  }
}
