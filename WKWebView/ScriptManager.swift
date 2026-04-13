import Foundation

struct ScriptManager {
    static func generateScript(settings: SettingsStore) -> String {
        var rules = [String]()
        
        // General Minimalist Rules
        rules.append("a[href='/'] svg, [aria-label='Instagram'], ._as9f { display: none !important; }")
        rules.append("a[href*='/direct/'], [aria-label*='Direct'], [aria-label*='Messenger'] { display: block !important; visibility: visible !important; opacity: 1 !important; }")
        
        if settings.hideReels {
            rules.append("a[href*='/reels/'], a[href$='/reels/'], [aria-label*='Reels'] { display: none !important; }")
        }
        
        if settings.hideExplore {
            rules.append("a[href*='/explore/'], [aria-label*='Search and explore'], [aria-label*='Explore'] { display: none !important; }")
        }
        
        // Stories: Final attempt with aria-labels and specific role
        if settings.hideStories {
            rules.append("section[role='menu'] { display: none !important; }")
            rules.append("[aria-label*='Stories'], [aria-label*='Story'] { display: none !important; }")
            rules.append("div._aac4, div._aack, div._aacm { display: none !important; }")
        }
        
        let cssString = rules.joined(separator: " ")
        
        let js = """
        (function() {
            const addStyle = (css) => {
                const style = document.createElement('style');
                style.innerHTML = css;
                document.head.appendChild(style);
            };
            
            addStyle(`\(cssString)`);
            
            const blocker = () => {
                const allElements = document.querySelectorAll('h3, h4, span, div, section');
                let caughtUpMarker = null;
                
                for (const el of allElements) {
                    if (el.innerText && el.innerText.includes("You're all caught up")) {
                        caughtUpMarker = el;
                        break;
                    }
                }

                const articles = document.querySelectorAll('article');
                articles.forEach(article => {
                    const text = article.innerText || "";
                    
                    if (caughtUpMarker) {
                        const markerRect = caughtUpMarker.getBoundingClientRect();
                        const articleRect = article.getBoundingClientRect();
                        if (articleRect.top > markerRect.top) {
                            article.style.setProperty('display', 'none', 'important');
                            return;
                        }
                    }

                    if (text.includes("Suggested for you") || text.includes("Suggested Posts") || text.includes("Sponsored") || text.includes("Suggested Reels")) {
                        article.style.setProperty('display', 'none', 'important');
                        return;
                    }
                    
                    const buttons = article.querySelectorAll('button, div[role="button"], span');
                    for (const btn of buttons) {
                        const btnText = btn.innerText || "";
                        if (btnText === 'Follow') {
                             article.style.setProperty('display', 'none', 'important');
                             break;
                        }
                    }
                });

                if (\(settings.hideStories)) {
                    document.querySelectorAll('section, div').forEach(el => {
                        if (el.getAttribute('aria-label') && el.getAttribute('aria-label').includes('Stories')) {
                            el.style.setProperty('display', 'none', 'important');
                        }
                        if (el.innerText && (el.innerText === 'Stories' || el.innerText === 'Your story')) {
                           // If it's a small container at the top of the feed
                           if (el.getBoundingClientRect().top < 300) {
                               let tray = el.closest('section') || el.closest('div._aac4');
                               if (tray) tray.style.setProperty('display', 'none', 'important');
                           }
                        }
                    });
                }
            };
            
            let timeout = null;
            const observer = new MutationObserver(() => {
                if (timeout) clearTimeout(timeout);
                timeout = setTimeout(blocker, 150);
            });
            
            observer.observe(document.body, { childList: true, subtree: true });
            blocker();
            setTimeout(blocker, 1000);
            setTimeout(blocker, 2500);
        })();
        """
        
        return js
    }
}
