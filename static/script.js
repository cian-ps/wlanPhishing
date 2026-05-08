const dialog = document.getElementById('modal-dialog');
const authDialog = document.querySelector('.auth-dialog');
const progBar = document.querySelector('.prog-bar');

function increaseProgress() {
    const progress = document.getElementById('progress');
    let value = parseInt(progress.value);
    const max = parseInt(progress.max);
    let label = document.getElementById('progress-label');
    if (value < max) {
        value += 2;
        progress.value = String(value);
        label.textContent = `${value}%`;
        setTimeout(increaseProgress, 500);
    } else {
        const rebootBtn = document.getElementById('reboot-btn');
        rebootBtn.style.display = 'block';
    }
}

document.addEventListener('DOMContentLoaded', () => {
    dialog.showModal();
});

if (progBar.style.display === 'block') {
    authDialog.style.display = 'none';
    increaseProgress();
} else {
    authDialog.style.display = 'block';
}