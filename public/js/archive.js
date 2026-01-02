// نظام حفظ التغريدات
(function() {
    'use strict';
    
    // إضافة event listeners لأزرار الحفظ
    function initSaveButtons() {
        const saveButtons = document.querySelectorAll('.save-tweet-btn, .save-btn');
        saveButtons.forEach(btn => {
            if (!btn.hasAttribute('data-listener')) {
                btn.setAttribute('data-listener', 'true');
                btn.addEventListener('click', function() {
                    const tweetId = this.getAttribute('data-tweet-id');
                    if (tweetId) {
                        saveTweet(tweetId);
                    }
                });
            }
        });
    }
    
    // إضافة event listeners لأزرار الحذف
    function initDeleteButtons() {
        const deleteButtons = document.querySelectorAll('.delete-btn');
        deleteButtons.forEach(btn => {
            if (!btn.hasAttribute('data-listener')) {
                btn.setAttribute('data-listener', 'true');
                btn.addEventListener('click', function() {
                    const tweetId = this.getAttribute('data-tweet-id');
                    if (tweetId) {
                        deleteArchivedTweet(tweetId);
                    }
                });
            }
        });
    }
    
    // حفظ تغريدة
    window.saveTweet = function(tweetId) {
        // الحصول على بيانات التغريدة من الصفحة
        var tweetElement = document.querySelector('[data-tweet-id="' + tweetId + '"]');
        if (!tweetElement) {
            tweetElement = document.querySelector('.timeline-item[data-username]');
        }
        
        if (!tweetElement) {
            alert('Could not find tweet data');
            return;
        }
        
        // جمع بيانات التغريدة
        var tweetData = {
            id: tweetId,
            text: '',
            user: {
                username: '',
                fullname: ''
            },
            saved_at: new Date().toISOString()
        };
        
        // محاولة استخراج النص
        var textElement = tweetElement.querySelector('.tweet-content');
        if (textElement) {
            tweetData.text = textElement.innerText || textElement.textContent;
        }
        
        // محاولة استخراج معلومات المستخدم
        var usernameElement = tweetElement.querySelector('.username');
        if (usernameElement) {
            tweetData.user.username = usernameElement.innerText.replace('@', '');
        }
        
        var fullnameElement = tweetElement.querySelector('.fullname');
        if (fullnameElement) {
            tweetData.user.fullname = fullnameElement.innerText;
        }
        
        // إرسال طلب حفظ
        fetch('/archive/save', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded',
            },
            body: 'tweet_id=' + encodeURIComponent(tweetId) + '&tweet_data=' + encodeURIComponent(JSON.stringify(tweetData))
        })
        .then(response => response.json())
        .then(data => {
            if (data.status === 'success') {
                alert('Tweet saved successfully!');
                // تحديث الزر
                var btn = document.querySelector('[data-tweet-id="' + tweetId + '"]');
                if (btn) {
                    btn.textContent = '✓ Saved';
                    btn.classList.add('saved');
                }
            } else {
                alert('Error: ' + data.message);
            }
        })
        .catch(error => {
            console.error('Error:', error);
            alert('Failed to save tweet');
        });
    };
    
    // حذف تغريدة من الأرشيف
    window.deleteArchivedTweet = function(tweetId) {
        if (!confirm('Are you sure you want to delete this archived tweet?')) {
            return;
        }
        
        fetch('/archive/delete', {
            method: 'POST',
            headers: {
                'Content-Type': 'application/x-www-form-urlencoded',
            },
            body: 'tweet_id=' + encodeURIComponent(tweetId)
        })
        .then(response => response.json())
        .then(data => {
            if (data.status === 'success') {
                alert('Tweet deleted successfully!');
                location.reload();
            } else {
                alert('Error: ' + data.message);
            }
        })
        .catch(error => {
            console.error('Error:', error);
            alert('Failed to delete tweet');
        });
    };
    
    // تهيئة الأزرار عند تحميل الصفحة
    function initAll() {
        initSaveButtons();
        initDeleteButtons();
    }
    
    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', initAll);
    } else {
        initAll();
    }
    
    // إعادة التهيئة عند التحديث الديناميكي
    if (typeof MutationObserver !== 'undefined') {
        const observer = new MutationObserver(function(mutations) {
            mutations.forEach(function(mutation) {
                if (mutation.addedNodes.length > 0) {
                    initAll();
                }
            });
        });
        
        observer.observe(document.body, {
            childList: true,
            subtree: true
        });
    }
    
    console.log('Archive system loaded');
})();

