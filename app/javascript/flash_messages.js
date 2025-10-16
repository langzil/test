document.addEventListener('DOMContentLoaded', () => {
  const flashMessages = document.querySelectorAll('section[class*="bg-"]');
  
  flashMessages.forEach((flash) => {
    // Auto-hide after 5 seconds (5000ms)
    setTimeout(() => {
      flash.style.animation = 'fadeOut 0.5s ease-out forwards';
      setTimeout(() => {
        flash.remove();
      }, 500);
    }, 5000);
  });
});