/**
 * EduConduct Web - Lógica de Interactividad
 */

document.addEventListener('DOMContentLoaded', () => {
    initTheme();
    initNavbarScroll();
    initStepInteractive();
    initFAQAccordion();
});

/* ==========================================================================
   Gestión de Tema (Claro / Oscuro)
   ========================================================================== */
function initTheme() {
    const themeBtn = document.getElementById('theme-toggle');
    const htmlElem = document.documentElement;

    // Obtener preferencia previa o de sistema
    const savedTheme = localStorage.getItem('educonduct_theme');
    if (savedTheme) {
        htmlElem.setAttribute('data-theme', savedTheme);
    } else {
        const prefersDark = window.matchMedia('(prefers-color-scheme: dark)').matches;
        htmlElem.setAttribute('data-theme', prefersDark ? 'dark' : 'light');
    }

    // Alternar tema
    themeBtn.addEventListener('click', () => {
        const currentTheme = htmlElem.getAttribute('data-theme');
        const newTheme = currentTheme === 'dark' ? 'light' : 'dark';
        
        htmlElem.setAttribute('data-theme', newTheme);
        localStorage.setItem('educonduct_theme', newTheme);
    });
}

/* ==========================================================================
   Efecto Scroll en Barra de Navegación
   ========================================================================== */
function initNavbarScroll() {
    const navbar = document.getElementById('navbar');

    window.addEventListener('scroll', () => {
        if (window.scrollY > 50) {
            navbar.classList.add('scrolled');
        } else {
            navbar.classList.remove('scrolled');
        }
    }, { passive: true });
}

/* ==========================================================================
   Sección Interactiva 'Cómo Funciona' (Pestañas)
   ========================================================================== */
function initStepInteractive() {
    const tabs = document.querySelectorAll('.step-tab');
    const panes = document.querySelectorAll('.step-pane');

    tabs.forEach(tab => {
        tab.addEventListener('click', () => {
            const stepNum = tab.getAttribute('data-step');

            // Quitar clase activa de todas las pestañas y paneles
            tabs.forEach(t => t.classList.remove('active'));
            panes.forEach(p => p.classList.remove('active'));

            // Activar la seleccionada
            tab.classList.add('active');
            const targetPane = document.getElementById(`step-pane-${stepNum}`);
            if (targetPane) {
                targetPane.classList.add('active');
            }
        });
    });
}

/* ==========================================================================
   Acordeón de Preguntas Frecuentes (FAQ)
   ========================================================================== */
function initFAQAccordion() {
    const questions = document.querySelectorAll('.faq-question');

    questions.forEach(question => {
        question.addEventListener('click', () => {
            const isExpanded = question.getAttribute('aria-expanded') === 'true';

            // Si se quiere que solo uno esté abierto a la vez, se descomenta lo siguiente:
            /*
            questions.forEach(q => {
                q.setAttribute('aria-expanded', 'false');
            });
            */

            question.setAttribute('aria-expanded', !isExpanded);
        });
    });
}

// Modal y descargas deshabilitados por solicitud del usuario
