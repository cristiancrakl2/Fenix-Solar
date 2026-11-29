import './bootstrap';
import Chart from 'chart.js/auto';

const refreshIntervalMs = 3_000;

const clock = document.querySelector('[data-clock]');
const updateClock = () => {
    if (clock) {
        clock.textContent = new Intl.DateTimeFormat('es-CO', {
            dateStyle: 'medium',
            timeStyle: 'short',
        }).format(new Date());
    }
};

updateClock();
window.setInterval(updateClock, 30_000);

const dashboard = document.querySelector('[data-dashboard-root]');

if (dashboard) {
    const periodSelect = dashboard.querySelector('[data-period]');
    const customRange = dashboard.querySelector('[data-custom-range]');
    const fromInput = dashboard.querySelector('[data-from]');
    const toInput = dashboard.querySelector('[data-to]');
    const temperatureCanvas = dashboard.querySelector('[data-temperature-chart]');
    const humidityCanvas = dashboard.querySelector('[data-humidity-chart]');
    const emptyStates = dashboard.querySelectorAll('[data-chart-empty]');
    const updatedAt = dashboard.querySelector('[data-updated-at]');
    const chartOptions = {
        responsive: true,
        maintainAspectRatio: false,
        animation: { duration: 250 },
        plugins: {
            legend: { display: false },
            tooltip: { mode: 'index', intersect: false },
        },
        interaction: { mode: 'index', intersect: false },
        scales: {
            x: {
                grid: { color: 'rgba(126, 145, 169, .08)' },
                ticks: { color: '#8090a4', maxTicksLimit: 7, maxRotation: 0 },
                border: { display: false },
            },
            y: {
                grid: { color: 'rgba(126, 145, 169, .1)' },
                ticks: { color: '#8090a4' },
                border: { display: false },
            },
        },
    };
    const charts = [
        new Chart(temperatureCanvas, {
            type: 'line',
            data: { labels: [], datasets: [{ data: [], borderColor: '#fb923c', backgroundColor: 'rgba(251, 146, 60, .12)', fill: true, tension: .35, pointRadius: 2, pointHoverRadius: 4 }] },
            options: chartOptions,
        }),
        new Chart(humidityCanvas, {
            type: 'line',
            data: { labels: [], datasets: [{ data: [], borderColor: '#60a5fa', backgroundColor: 'rgba(96, 165, 250, .1)', fill: true, tension: .35, pointRadius: 2, pointHoverRadius: 4 }] },
            options: chartOptions,
        }),
    ];

    const getJson = async (url) => {
        const response = await fetch(url, { cache: 'no-store', headers: { Accept: 'application/json' } });

        if (!response.ok) {
            throw new Error(`La consulta respondió HTTP ${response.status}`);
        }

        return response.json();
    };

    const formatDetection = (value) => value === null || value === undefined
        ? 'Sin dato'
        : value
            ? 'Detectado'
            : 'Sin detección';

    const fetchCharts = async () => {
        const url = new URL(dashboard.dataset.chartUrl, window.location.origin);
        url.searchParams.set('period', periodSelect.value);
        if (dashboard.dataset.deviceId) url.searchParams.set('device_id', dashboard.dataset.deviceId);

        if (periodSelect.value === 'custom') {
            if (!fromInput.value || !toInput.value) return;
            url.searchParams.set('from', fromInput.value);
            url.searchParams.set('to', toInput.value);
        }

        const result = await getJson(url);
        const rows = result.measurements;
        const labels = rows.map((row) => new Date(row.registrada_en).toLocaleString('es-CO', { dateStyle: 'short', timeStyle: 'short' }));
        const values = rows.map((row) => [row.temperatura_c, row.humedad_pct].map((value) => (
            value === null || value === undefined ? null : Number(value)
        )));

        charts.forEach((chart, index) => {
            chart.data.labels = labels;
            chart.data.datasets[0].data = values.map((reading) => reading[index]);
            chart.update();
        });

        const hasData = charts.map((chart, index) => chart.data.datasets[0].data.some((value) => value !== null));
        emptyStates.forEach((empty, index) => { empty.hidden = hasData[index]; });
        temperatureCanvas.hidden = !hasData[0];
        humidityCanvas.hidden = !hasData[1];
    };

    const fetchSummary = async () => {
        const result = await getJson(dashboard.dataset.summaryUrl);
        if (result.latest) {
            dashboard.querySelector('[data-temperature]').textContent = result.latest.temperatura_c ?? '—';
            dashboard.querySelector('[data-humidity]').textContent = result.latest.humedad_pct ?? '—';
            dashboard.querySelector('[data-last-reading]').textContent = result.latest.registrada_en;
            dashboard.querySelector('[data-humidity-time]').textContent = result.latest.registrada_en;
            dashboard.querySelector('[data-mq4-value]').textContent = result.latest.mq4_analogico ?? '—';
            dashboard.querySelector('[data-gas-status]').textContent = formatDetection(result.latest.gas_detectado);
            dashboard.querySelector('[data-fire-value]').textContent = result.latest.fuego_analogico ?? '—';
            dashboard.querySelector('[data-fire-status]').textContent = formatDetection(result.latest.fuego_detectado);
        }

        const trend = dashboard.querySelector('[data-temperature-trend]');
        trend.textContent = result.temperature_trend === null
            ? 'Sin tendencia disponible'
            : `${result.temperature_trend > 0 ? '+' : ''}${result.temperature_trend} °C vs. lectura anterior`;

        if (result.device) {
            dashboard.querySelector('[data-device-name]').textContent = result.device.nombre;
            dashboard.querySelector('[data-admin-device-state]').textContent = result.device.estado;
        }
        dashboard.querySelector('[data-connection]').textContent = result.connection.replaceAll('_', ' ');
        const headerConnection = document.querySelector('[data-header-connection]');
        if (headerConnection) {
            headerConnection.classList.toggle('online', result.connection === 'conectado');
            headerConnection.classList.toggle('offline', result.connection !== 'conectado');
            headerConnection.lastChild.textContent = result.connection === 'conectado' ? 'En línea' : 'Sin datos recientes';
        }
        dashboard.querySelector('[data-alert-count]').textContent = result.active_alerts;

        const environment = dashboard.querySelector('[data-environment]');
        environment.textContent = result.environment.replaceAll('_', ' ');
        environment.className = `environment-state state-${result.environment}`;

        if (updatedAt) updatedAt.textContent = `Última consulta ${new Date().toLocaleTimeString('es-CO')}`;
    };

    const refresh = async () => {
        try {
            await Promise.all([fetchSummary(), fetchCharts()]);
        } catch (error) {
            console.error('No fue posible actualizar el panel Fénix Solar:', error);
            if (updatedAt) updatedAt.textContent = 'No se pudo actualizar; revisa la conexión.';
        }
    };

    periodSelect.addEventListener('change', () => {
        customRange.hidden = periodSelect.value !== 'custom';
        if (periodSelect.value !== 'custom') refresh();
    });
    dashboard.querySelector('[data-apply-range]').addEventListener('click', refresh);
    refresh();
    window.setInterval(refresh, Math.max(refreshIntervalMs, Number(dashboard.dataset.refreshInterval) * 1000 || refreshIntervalMs));
}

const liveTableSelector = '[data-live-table]';
let liveTable = document.querySelector(liveTableSelector);

if (liveTable) {
    const refreshTable = async () => {
        try {
            if (document.hidden || liveTable.contains(document.activeElement)) return;

            const response = await fetch(window.location.href, { cache: 'no-store' });
            if (!response.ok || response.redirected) return;

            const page = new DOMParser().parseFromString(await response.text(), 'text/html');
            const updatedTable = page.querySelector(liveTableSelector);
            if (updatedTable && !liveTable.contains(document.activeElement)
                && !liveTable.isEqualNode(updatedTable)) {
                liveTable.replaceWith(updatedTable);
                liveTable = updatedTable;
            }
        } catch (error) {
            console.error('No fue posible actualizar la tabla:', error);
        } finally {
            window.setTimeout(refreshTable, refreshIntervalMs);
        }
    };

    window.setTimeout(refreshTable, refreshIntervalMs);
}
