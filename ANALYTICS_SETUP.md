# Vercel Web Analytics Setup Guide

This Cloud Browser application is configured with **Vercel Web Analytics** to track application usage, page views, and custom events.

## Getting Started with Vercel Web Analytics

### Prerequisites

- A Vercel account ([sign up for free](https://vercel.com/signup))
- This application deployed to Vercel

### Enable Web Analytics

1. Go to your [Vercel Dashboard](https://vercel.com/dashboard)
2. Select your Cloud Browser project
3. Click the **Analytics** tab
4. Click **Enable** to activate Web Analytics
5. Deploy your application (if not already deployed)

> **Note:** Enabling Web Analytics will add new routes (scoped at `/_vercel/insights/*`) after your next deployment.

### What's Included

This application comes with automatic analytics integration:

- **Client-side script** (`/public/analytics.js`): Automatically loads the Vercel analytics tracking script
- **Page view tracking**: Automatically tracks when users visit each page
- **Custom event support**: Use `window.trackAnalyticsEvent()` to track custom interactions

### Automatic Tracking

The following events are automatically tracked:

- **Page Views**: Tracked when users load any page in the application
- **Page Visibility**: Tracked when the page becomes visible after being hidden

### Custom Event Tracking

You can track custom events in your JavaScript code:

```javascript
// Track a custom event
window.trackAnalyticsEvent('browser_connected', {
  'quality': 'high',
  'region': 'us-east-1'
});

// Track a VNC session
window.trackAnalyticsEvent('vnc_session_start', {
  'duration_ms': 5000,
  'connection_type': 'websocket'
});
```

### Accessing Analytics Data

Once your application is deployed to Vercel and analytics is enabled:

1. Go to your Vercel Project Dashboard
2. Click the **Analytics** tab
3. View your analytics data:
   - **Web Vitals**: Core Web Vitals metrics
   - **Analytics**: Page views, custom events, and more
   - **Filtering**: Filter data by path, device type, browser, etc.

### Advanced Features

Users on **Pro and Enterprise** plans can:

- Add additional custom events to track user interactions
- Set up custom properties and dimensions
- Create custom dashboards
- Export analytics data

Learn more: [Vercel Analytics Documentation](https://vercel.com/docs/analytics)

## Environment Variables

The application does not require any additional environment variables for analytics. The `@vercel/analytics` package is included in `package.json` and the client-side script handles the rest.

## Troubleshooting

### Analytics Not Showing Data

1. **Verify deployment**: Ensure your application is deployed to Vercel
2. **Enable analytics**: Confirm Web Analytics is enabled in the Dashboard
3. **Wait for data**: It may take a few minutes for data to appear
4. **Check browser console**: Look for the analytics script loading in the Network tab (`/_vercel/insights/script.js`)

### Script Not Loading

If the analytics script is not loading:

1. Check that your application is deployed on Vercel (not a preview)
2. Verify Web Analytics is enabled in your project settings
3. Check browser DevTools Network tab for failed script loads
4. Ensure no browser extensions are blocking the analytics script

## Privacy and Compliance

Vercel Web Analytics respects user privacy:

- **No cookies**: Uses web standards like Navigation Timing API instead of cookies
- **Privacy-focused**: GDPR, CCPA, and other privacy regulations compliant
- **User-friendly**: Doesn't track personal information
- **Lightweight**: Minimal performance impact

Learn more: [Vercel Analytics Privacy Policy](https://vercel.com/docs/analytics/privacy-policy)

## Next Steps

Now that you have Vercel Web Analytics set up, you can:

1. **Learn about custom events**: [Custom Events Documentation](https://vercel.com/docs/analytics/custom-events)
2. **Filter analytics data**: [Filtering Guide](https://vercel.com/docs/analytics/filtering)
3. **Explore pricing**: [Analytics Pricing](https://vercel.com/docs/analytics/limits-and-pricing)
4. **Read about the package**: [`@vercel/analytics` Package Documentation](https://vercel.com/docs/analytics/package)

## Support

For more information about Vercel Web Analytics, visit:
- [Vercel Analytics Documentation](https://vercel.com/docs/analytics)
- [Vercel Community Discord](https://discord.gg/vercel)
- [GitHub Issues](https://github.com/vercel/analytics)
