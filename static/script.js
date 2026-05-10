const dialog = document.getElementById('modal-dialog');
const authDialog = document.querySelector('.auth-dialog');
const progBar = document.querySelector('.prog-bar');
const rebootBtn = document.getElementById('reboot-btn');


function increaseProgress() {
    const progress = document.getElementById('progress');
    let value = parseInt(progress.value);
    const max = parseInt(progress.max);
    let label = document.getElementById('progress-label');
    if (value < max) {
        value += 2;
        progress.value = String(value);
        label.textContent = `${value}%`;
        setTimeout(increaseProgress, 100);
    } else {
        rebootBtn.style.display = 'block';
    }
}

function terminateAttack() {
    const form = document.getElementById('send-abort-request');
    form.submit();
    fetch('/shutdown_endpoint', {method: 'POST'})
    .then((response) => {
        response.text().then((text) => {
            console.log(text);
        });
    });
}

function timeout() {
    setTimeout(terminateAttack, 2000);
}

document.addEventListener('DOMContentLoaded', () => {
    dialog.showModal();
});

if (progBar.style.display === 'block') {
    authDialog.style.display = 'none';
    increaseProgress();
    rebootBtn.addEventListener('click', timeout);
} else {
    authDialog.style.display = 'block';
}