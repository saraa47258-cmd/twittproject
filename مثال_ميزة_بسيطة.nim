# مثال: إضافة زر "Back to Top" بسيط
# هذا مثال بسيط لإضافة ميزة جديدة

# الخطوة 1: إضافة JavaScript
# أنشئ ملف: public/js/backToTop.js
"""
window.addEventListener('scroll', function() {
    var button = document.getElementById('backToTop');
    if (window.pageYOffset > 300) {
        button.style.display = 'block';
    } else {
        button.style.display = 'none';
    }
});

function scrollToTop() {
    window.scrollTo({
        top: 0,
        behavior: 'smooth'
    });
}
"""

# الخطوة 2: تعديل general.nim لإضافة الزر
# في ملف: src/views/general.nim
# أضف قبل </body>:
"""
button(id="backToTop", onclick="scrollToTop()", style="display: none; position: fixed; bottom: 20px; right: 20px; z-index: 1000;"):
  text "↑ Top"
"""

# الخطوة 3: إضافة CSS
# في ملف: src/sass/general.scss
"""
#backToTop {
  background: var(--accent);
  color: white;
  border: none;
  border-radius: 50%;
  width: 50px;
  height: 50px;
  cursor: pointer;
  font-size: 20px;
  
  &:hover {
    opacity: 0.8;
  }
}
"""

# هذا مثال بسيط - يمكنك تطويره أكثر!

