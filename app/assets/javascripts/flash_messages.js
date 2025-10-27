document.addEventListener('DOMContentLoaded', function() {
  initFlashMessages();
});

// Also handle Turbo page loads
document.addEventListener('turbo:load', function() {
  initFlashMessages();
});

function initFlashMessages() {
  const flashMessages = document.querySelectorAll('.flash-message');

  flashMessages.forEach(function(flash) {
    const flashType = flash.getAttribute('data-flash-type');

    // Auto-dismiss non-error messages after 5 seconds
    if (flashType !== 'alert' && flashType !== 'error') {
      setTimeout(function() {
        dismissFlash(flash);
      }, 5000);
    }

    // Add click handler to dismiss button
    const dismissBtn = flash.querySelector('[data-dismiss-flash]');
    if (dismissBtn) {
      dismissBtn.addEventListener('click', function() {
        dismissFlash(flash);
      });
    }
  });
}

function dismissFlash(flashElement) {
  // Add fade-out animation
  flashElement.style.opacity = '0';
  flashElement.style.transform = 'translateX(100%)';

  // Remove element after animation completes
  setTimeout(function() {
    if (flashElement.parentNode) {
      flashElement.parentNode.removeChild(flashElement);
    }
  }, 300);
}
