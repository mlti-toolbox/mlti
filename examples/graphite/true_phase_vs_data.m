clear; clc; clf; hold on;

data = load("graphite_data_stats.mat");
results = load("results\graphite_MAP_results.mat");

lnkf = results.x(1);
lnCf = results.x(2);
lnhf = results.x(3);
lnks_perp = results.x(4);
lnks_par = results.x(5);
lnCs = results.x(6);
Os1 = results.x(8);
Os2 = results.x(9);
Os3 = results.x(10);

x_max = calculate_x_max(lnks_perp, lnks_par, lnCs, data.f, data.Xprobe);
Nx = 256;
consts = load("examples\graphite\constants\graphite_constants.mat");
% OTHER DETERMINISTIC PARAMS
lnaf = consts.lnaf;
lnas = consts.lnas;
logitRf = consts.logitRf;
logitRs = consts.logitRs;
lnRth = consts.lnRth;

Sxx = data.Sxx;
Syy = data.Syy;
Sxy = data.Sxy;
P = consts.P;

for i=1:numel(Sxx)
    T0tilde{i} = ForwardModel("iso", "uni", true).solve( ...
        {lnkf}, {}, lnCf, lnaf, logitRf, lnhf, ...
        {lnks_perp, lnks_par},  {Os1, Os2, Os3},  lnCs, lnas, logitRs, [], ...
        lnRth, Sxx(i), Syy(i), Sxy(i), P, data.f, x_max, Nx, data.Xprobe(i,:) ...
    );
end
errorbar(data.f, squeeze(unwrap(data.mu)), 2./sqrt(squeeze(data.kappa_mu)), 'k')
for i = 1:numel(T0tilde)
    plot(data.f, unwrap(angle(squeeze(T0tilde{i}))))
end
xscale log

function x_max = calculate_x_max(lnks_perp, lnks_par, lnCs, f, Xprobe)
    Ds_perp = exp(get_val(lnks_perp)-get_val(lnCs)); % mm^2/s
    Ds_par = exp(get_val(lnks_par)-get_val(lnCs)); % mm^2/s
    Lths = sqrt(reshape(max(Ds_perp, Ds_par),1,1,[]) ./ pi ./ reshape(f,1,1,1,1,[])); % um
    x_max = max(5*max(sqrt(sum(Xprobe.^2, 2))), 2*Lths);
end