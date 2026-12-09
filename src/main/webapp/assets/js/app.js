document.addEventListener("DOMContentLoaded", () => {
    // =========================================================================
    // 1. Dark / Light Theme Toggle (persisted in localStorage)
    // =========================================================================
    const root = document.documentElement;
    const savedTheme = localStorage.getItem("englishhub_theme");
    if (savedTheme === "dark") {
        root.setAttribute("data-theme", "dark");
    }

    const themeBtn = document.getElementById("theme-toggle-btn");
    function updateThemeIcon() {
        if (!themeBtn) return;
        const isDark = root.getAttribute("data-theme") === "dark";
        themeBtn.textContent = isDark ? "☀" : "☾";
        themeBtn.setAttribute("title", isDark ? "Chuyển sang chế độ sáng" : "Chuyển sang chế độ tối");
    }
    updateThemeIcon();
    if (themeBtn) {
        themeBtn.addEventListener("click", () => {
            const isDark = root.getAttribute("data-theme") === "dark";
            if (isDark) {
                root.removeAttribute("data-theme");
                localStorage.setItem("englishhub_theme", "light");
            } else {
                root.setAttribute("data-theme", "dark");
                localStorage.setItem("englishhub_theme", "dark");
            }
            updateThemeIcon();
        });
    }

    // =========================================================================
    // 2. Mobile Navigation Drawer
    // =========================================================================
    const mobileBtn = document.getElementById("mobile-menu-btn");
    const mobileNav = document.getElementById("mobile-nav");
    if (mobileBtn && mobileNav) {
        mobileBtn.addEventListener("click", () => {
            const isOpen = mobileNav.classList.toggle("open");
            mobileBtn.setAttribute("aria-expanded", String(isOpen));
        });
    }

    // =========================================================================
    // 3. Toast Auto-Dismiss
    // =========================================================================
    const toast = document.getElementById("app-toast");
    if (toast) {
        setTimeout(() => {
            toast.style.opacity = "0";
            toast.style.transition = "opacity 0.35s ease";
            setTimeout(() => toast.remove(), 360);
        }, 3500);
    }

    // =========================================================================
    // 4. English Speech Synthesis (US / UK accent + 0.8x / 1.0x speed)
    // =========================================================================
    let speechAccent = localStorage.getItem("englishhub_accent") || "en-US";
    let speechRate = parseFloat(localStorage.getItem("englishhub_rate") || "0.95");

    function speakText(text, customRate) {
        if (!("speechSynthesis" in window) || !text) {
            alert("Trình duyệt không hỗ trợ đọc phát âm tự động (Web Speech API).");
            return;
        }
        window.speechSynthesis.cancel();
        const utterance = new SpeechSynthesisUtterance(text);
        utterance.lang = speechAccent;
        utterance.rate = customRate || speechRate;
        window.speechSynthesis.speak(utterance);
    }

    document.querySelectorAll("[data-accent]").forEach((btn) => {
        if (btn.getAttribute("data-accent") === speechAccent) {
            btn.classList.add("active");
        }
        btn.addEventListener("click", () => {
            speechAccent = btn.getAttribute("data-accent");
            localStorage.setItem("englishhub_accent", speechAccent);
            document.querySelectorAll("[data-accent]").forEach((b) => b.classList.remove("active"));
            btn.classList.add("active");
        });
    });

    document.querySelectorAll("[data-rate]").forEach((btn) => {
        if (Math.abs(parseFloat(btn.getAttribute("data-rate")) - speechRate) < 0.06) {
            btn.classList.add("active");
        }
        btn.addEventListener("click", () => {
            speechRate = parseFloat(btn.getAttribute("data-rate"));
            localStorage.setItem("englishhub_rate", String(speechRate));
            document.querySelectorAll("[data-rate]").forEach((b) => b.classList.remove("active"));
            btn.classList.add("active");
        });
    });

    document.querySelectorAll("[data-speak]").forEach((btn) => {
        btn.addEventListener("click", (e) => {
            e.stopPropagation();
            const customRate = btn.getAttribute("data-custom-rate") ? parseFloat(btn.getAttribute("data-custom-rate")) : null;
            speakText(btn.getAttribute("data-speak"), customRate);
        });
    });

    // =========================================================================
    // 5. Interactive 3D Flashcard Deck (Progress bar + Shuffle + Shortcuts)
    // =========================================================================
    const deckEl = document.getElementById("flashcard-deck");
    if (deckEl) {
        let items = Array.from(deckEl.querySelectorAll(".flashcard-data-item"));
        const cardEl = document.getElementById("active-flashcard");
        const frontWord = document.getElementById("fc-front-word");
        const frontPos = document.getElementById("fc-front-pos");
        const backReading = document.getElementById("fc-back-reading");
        const backPhonetic = document.getElementById("fc-back-phonetic");
        const backMeaning = document.getElementById("fc-back-meaning");
        const backExample = document.getElementById("fc-back-example");
        const backExampleVi = document.getElementById("fc-back-example-vi");
        const counterEl = document.getElementById("fc-counter");
        const progressEl = document.getElementById("fc-progress-fill");
        const speakBtn = document.getElementById("fc-speak-btn");
        const prevBtn = document.getElementById("fc-prev-btn");
        const nextBtn = document.getElementById("fc-next-btn");
        const flipBtn = document.getElementById("fc-flip-btn");
        const shuffleBtn = document.getElementById("fc-shuffle-btn");

        let index = 0;

        function renderCard() {
            if (items.length === 0) return;
            const item = items[index];
            cardEl.classList.remove("is-flipped");

            frontWord.textContent = item.dataset.term || "";
            frontPos.textContent = item.dataset.pos || "";
            backReading.textContent = item.dataset.reading || "";
            backPhonetic.textContent = item.dataset.phonetic || "";
            backMeaning.textContent = item.dataset.meaning || "";
            backExample.textContent = item.dataset.example || "";
            backExampleVi.textContent = item.dataset.exampleVi || "";
            counterEl.textContent = `Thẻ ${index + 1} / ${items.length}`;
            if (progressEl) {
                progressEl.style.width = `${Math.round(((index + 1) / items.length) * 100)}%`;
            }
            speakBtn.setAttribute("data-speak", item.dataset.speak || item.dataset.term || "");
        }

        function flipCard() {
            cardEl.classList.toggle("is-flipped");
        }

        cardEl.addEventListener("click", flipCard);
        flipBtn.addEventListener("click", flipCard);
        prevBtn.addEventListener("click", () => {
            index = (index - 1 + items.length) % items.length;
            renderCard();
        });
        nextBtn.addEventListener("click", () => {
            index = (index + 1) % items.length;
            renderCard();
        });
        if (shuffleBtn) {
            shuffleBtn.addEventListener("click", () => {
                for (let i = items.length - 1; i > 0; i--) {
                    const j = Math.floor(Math.random() * (i + 1));
                    [items[i], items[j]] = [items[j], items[i]];
                }
                index = 0;
                renderCard();
            });
        }

        document.addEventListener("keydown", (e) => {
            if (e.target.tagName === "INPUT" || e.target.tagName === "SELECT" || e.target.tagName === "TEXTAREA") return;
            if (e.code === "Space") {
                e.preventDefault();
                flipCard();
            } else if (e.code === "ArrowRight") {
                index = (index + 1) % items.length;
                renderCard();
            } else if (e.code === "ArrowLeft") {
                index = (index - 1 + items.length) % items.length;
                renderCard();
            } else if (e.key === "s" || e.key === "S") {
                speakText(speakBtn.getAttribute("data-speak"));
            }
        });

        renderCard();
    }

    // =========================================================================
    // 6. Quiz Progress Counter & Elapsed Timer
    // =========================================================================
    const quizForm = document.getElementById("quiz-form");
    if (quizForm) {
        const totalQ = parseInt(quizForm.dataset.total || "0", 10);
        const answeredEl = document.getElementById("quiz-answered-count");
        const barEl = document.getElementById("quiz-progress-fill");
        const timerEl = document.getElementById("quiz-timer");

        function updateQuizProgress() {
            const names = new Set();
            quizForm.querySelectorAll("input[type='radio']:checked").forEach((r) => names.add(r.name));
            const count = names.size;
            if (answeredEl) answeredEl.textContent = `${count} / ${totalQ} câu đã chọn`;
            if (barEl && totalQ > 0) barEl.style.width = `${Math.round((count / totalQ) * 100)}%`;
        }

        quizForm.addEventListener("change", updateQuizProgress);
        updateQuizProgress();

        if (timerEl) {
            let seconds = 0;
            setInterval(() => {
                seconds++;
                const mm = String(Math.floor(seconds / 60)).padStart(2, "0");
                const ss = String(seconds % 60).padStart(2, "0");
                timerEl.textContent = `${mm}:${ss}`;
            }, 1000);
        }
    }

    // =========================================================================
    // 7. Interactive Listening & Dictation Practice (/listening)
    // =========================================================================
    const listenApp = document.getElementById("listening-app");
    if (listenApp) {
        const items = Array.from(listenApp.querySelectorAll(".listen-data-item"));
        const counterEl = document.getElementById("ls-counter");
        const scoreEl = document.getElementById("ls-score");
        const progressEl = document.getElementById("ls-progress-fill");
        const modeSelect = document.getElementById("ls-mode");
        const playBtn = document.getElementById("ls-play-btn");
        const slowBtn = document.getElementById("ls-slow-btn");
        const hintBtn = document.getElementById("ls-hint-btn");
        const hintBox = document.getElementById("ls-hint-box");
        const inputEl = document.getElementById("ls-input");
        const checkBtn = document.getElementById("ls-check-btn");
        const nextBtn = document.getElementById("ls-next-btn");
        const feedbackEl = document.getElementById("ls-feedback");
        const activePanel = document.getElementById("ls-active-panel");
        const finishPanel = document.getElementById("ls-finish-panel");
        const finalScoreEl = document.getElementById("ls-final-score");
        const xpInputEl = document.getElementById("ls-correct-count-input");
        const restartBtn = document.getElementById("ls-restart-btn");

        let idx = 0;
        let correctCount = 0;
        let checkedCurrent = false;

        function normalize(str) {
            return (str || "")
                .toLowerCase()
                .replace(/[^a-z0-9\s']/g, "")
                .replace(/\s+/g, " ")
                .trim();
        }

        function currentTarget() {
            const item = items[idx];
            if (!item) return "";
            return modeSelect && modeSelect.value === "sentence" && item.dataset.example
                ? item.dataset.example
                : item.dataset.term;
        }

        function renderQuestion() {
            if (items.length === 0) return;
            checkedCurrent = false;
            inputEl.value = "";
            inputEl.disabled = false;
            hintBox.style.display = "none";
            feedbackEl.style.display = "none";
            feedbackEl.className = "listening-feedback";
            checkBtn.style.display = "inline-flex";
            nextBtn.style.display = "none";

            counterEl.textContent = `Câu ${idx + 1} / ${items.length}`;
            scoreEl.textContent = `Đúng: ${correctCount}`;
            if (progressEl) {
                progressEl.style.width = `${Math.round(((idx + 1) / items.length) * 100)}%`;
            }
            inputEl.focus();
        }

        function checkAnswer() {
            if (checkedCurrent || items.length === 0) return;
            const item = items[idx];
            const target = currentTarget();
            const userVal = inputEl.value;
            if (!userVal.trim()) {
                inputEl.focus();
                return;
            }
            checkedCurrent = true;
            inputEl.disabled = true;
            const isRight = normalize(userVal) === normalize(target);
            if (isRight) {
                correctCount++;
                feedbackEl.className = "listening-feedback correct";
                feedbackEl.innerHTML = `✓ Chính xác! <strong>${target}</strong> (${item.dataset.reading || ""}) — ${item.dataset.meaning || ""}`;
            } else {
                feedbackEl.className = "listening-feedback wrong";
                feedbackEl.innerHTML = `✕ Chưa đúng. Đáp án chuẩn: <strong>${target}</strong> (${item.dataset.reading || ""}) — ${item.dataset.meaning || ""}`;
            }
            feedbackEl.style.display = "block";
            scoreEl.textContent = `Đúng: ${correctCount}`;
            checkBtn.style.display = "none";
            nextBtn.style.display = "inline-flex";
            nextBtn.textContent = idx === items.length - 1 ? "Xem kết quả →" : "Câu tiếp theo →";
        }

        playBtn.addEventListener("click", () => speakText(currentTarget(), speechRate));
        slowBtn.addEventListener("click", () => speakText(currentTarget(), 0.72));
        hintBtn.addEventListener("click", () => {
            const item = items[idx];
            const target = currentTarget();
            const masked = target.split(" ").map((w) => w.length > 2 ? w[0] + "•".repeat(w.length - 1) : w).join(" ");
            hintBox.innerHTML = `<strong>Gợi ý:</strong> ${masked} · Nghĩa: <em>${item.dataset.meaning}</em> ${item.dataset.reading ? `(${item.dataset.reading})` : ""}`;
            hintBox.style.display = "block";
        });
        checkBtn.addEventListener("click", checkAnswer);
        inputEl.addEventListener("keydown", (e) => {
            if (e.key === "Enter") {
                e.preventDefault();
                if (!checkedCurrent) checkAnswer();
                else nextBtn.click();
            }
        });
        nextBtn.addEventListener("click", () => {
            if (idx < items.length - 1) {
                idx++;
                renderQuestion();
                speakText(currentTarget(), speechRate);
            } else {
                activePanel.style.display = "none";
                finishPanel.style.display = "block";
                finalScoreEl.textContent = `${correctCount} / ${items.length} câu chính xác (+${correctCount * 15} XP)`;
                if (xpInputEl) xpInputEl.value = String(correctCount);
            }
        });
        if (modeSelect) {
            modeSelect.addEventListener("change", () => {
                idx = 0;
                correctCount = 0;
                activePanel.style.display = "block";
                finishPanel.style.display = "none";
                renderQuestion();
            });
        }
        if (restartBtn) {
            restartBtn.addEventListener("click", () => {
                idx = 0;
                correctCount = 0;
                activePanel.style.display = "block";
                finishPanel.style.display = "none";
                renderQuestion();
            });
        }

        renderQuestion();
    }

    // =========================================================================
    // 8. Lesson Selector Auto-Navigate & Confirmations & Admin Quick Edit
    // =========================================================================
    document.querySelectorAll("[data-nav-select]").forEach((sel) => {
        sel.addEventListener("change", () => {
            const baseUrl = sel.getAttribute("data-nav-select");
            window.location.href = `${baseUrl}?lessonId=${encodeURIComponent(sel.value)}`;
        });
    });

    document.querySelectorAll("form[data-confirm]").forEach((form) => {
        form.addEventListener("submit", (e) => {
            if (!confirm(form.getAttribute("data-confirm"))) {
                e.preventDefault();
            }
        });
    });

    // Admin quick edit Lesson
    const lessonForm = document.getElementById("admin-lesson-form");
    if (lessonForm) {
        const titleEl = document.getElementById("lesson-form-title");
        const actionInput = document.getElementById("lesson-form-action");
        const idInput = document.getElementById("lesson-form-id");
        const cancelBtn = document.getElementById("lesson-edit-cancel");

        document.querySelectorAll("[data-edit-lesson]").forEach((btn) => {
            btn.addEventListener("click", () => {
                actionInput.value = "updateLesson";
                idInput.value = btn.dataset.id;
                lessonForm.querySelector("[name='levelCode']").value = btn.dataset.level;
                lessonForm.querySelector("[name='lessonNumber']").value = btn.dataset.number;
                lessonForm.querySelector("[name='title']").value = btn.dataset.title;
                lessonForm.querySelector("[name='nativeTitle']").value = btn.dataset.native;
                lessonForm.querySelector("[name='description']").value = btn.dataset.desc;
                lessonForm.querySelector("[name='estimatedMinutes']").value = btn.dataset.minutes;
                titleEl.textContent = `Chỉnh sửa Bài học #${btn.dataset.id}`;
                cancelBtn.style.display = "inline-flex";
                lessonForm.scrollIntoView({ behavior: "smooth", block: "center" });
            });
        });

        if (cancelBtn) {
            cancelBtn.addEventListener("click", () => {
                lessonForm.reset();
                actionInput.value = "createLesson";
                idInput.value = "";
                titleEl.textContent = "Thêm Bài học Tiếng Anh mới";
                cancelBtn.style.display = "none";
            });
        }
    }

    // Admin quick edit Vocabulary
    const vocabForm = document.getElementById("admin-vocab-form");
    if (vocabForm) {
        const titleEl = document.getElementById("vocab-form-title");
        const actionInput = document.getElementById("vocab-form-action");
        const idInput = document.getElementById("vocab-form-id");
        const cancelBtn = document.getElementById("vocab-edit-cancel");

        document.querySelectorAll("[data-edit-vocab]").forEach((btn) => {
            btn.addEventListener("click", () => {
                actionInput.value = "updateVocab";
                idInput.value = btn.dataset.id;
                vocabForm.querySelector("[name='lessonId']").value = btn.dataset.lessonId;
                vocabForm.querySelector("[name='term']").value = btn.dataset.term;
                vocabForm.querySelector("[name='reading']").value = btn.dataset.reading;
                vocabForm.querySelector("[name='phonetic']").value = btn.dataset.phonetic;
                vocabForm.querySelector("[name='meaningVi']").value = btn.dataset.meaning;
                vocabForm.querySelector("[name='partOfSpeech']").value = btn.dataset.pos;
                vocabForm.querySelector("[name='exampleSentence']").value = btn.dataset.example;
                vocabForm.querySelector("[name='exampleVi']").value = btn.dataset.exampleVi;
                titleEl.textContent = `Chỉnh sửa Từ vựng: ${btn.dataset.term}`;
                cancelBtn.style.display = "inline-flex";
                vocabForm.scrollIntoView({ behavior: "smooth", block: "center" });
            });
        });

        if (cancelBtn) {
            cancelBtn.addEventListener("click", () => {
                vocabForm.reset();
                actionInput.value = "createVocab";
                idInput.value = "";
                titleEl.textContent = "Thêm Từ vựng Tiếng Anh mới";
                cancelBtn.style.display = "none";
            });
        }
    }
});
