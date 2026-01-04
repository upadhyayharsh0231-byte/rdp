/**
 * Vercel Web Analytics Integration
 * 
 * This script initializes Vercel Web Analytics for the Cloud Browser application.
 * It tracks page views, user interactions, and custom events to provide insights
 * into application usage and performance.
 * 
 * Note: Requires deployment on Vercel with Web Analytics enabled in the dashboard.
 */

(function initializeAnalytics() {
  // Initialize the web analytics queue if not already present
  window.va = window.va || function () {
    (window.vaq = window.vaq || []).push(arguments);
  };

  // Dynamically load the Vercel analytics script
  const script = document.createElement('script');
  script.defer = true;
  script.src = '/_vercel/insights/script.js';
  script.onerror = function() {
    console.debug('Vercel Analytics script not available - application not deployed on Vercel or analytics not enabled');
  };
  document.head.appendChild(script);

  /**
   * Track custom events for application-specific interactions
   * 
   * Usage:
   *   trackEvent('browser_connect', { 'region': 'us-east-1' })
   *   trackEvent('vnc_session_start', { 'duration_ms': 5000 })
   */
  window.trackAnalyticsEvent = function(eventName, properties = {}) {
    if (window.va) {
      window.va('event', {
        name: eventName,
        ...properties
      });
    }
  };

  // Track page views automatically
  window.trackAnalyticsEvent('page_view', {
    'path': window.location.pathname,
    'timestamp': new Date().toISOString()
  });

  // Track when the page becomes visible
  document.addEventListener('visibilitychange', function() {
    if (!document.hidden) {
      window.trackAnalyticsEvent('page_visible', {
        'path': window.location.pathname,
        'timestamp': new Date().toISOString()
      });
    }
  });
})();
