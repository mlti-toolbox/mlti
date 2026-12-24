clear; clc; close all;

load("isoisoex_data_corrupted.mat", "sigmaD_true");
load("isoisoex_data_stats.mat", "kappa");

varsigmaD = rad2deg(1./sqrt(cat(5,kappa{:})));
sigmaD_true = rad2deg(cat(5, sigmaD_true{:}));

% figure(1); clf; hold on;
% scatter(sigmaD_true(:), ...
%         varsigmaD(:), 10, "filled")
% lims = [1, 10];
% plot(lims, lims, '--k', LineWidth=2)
% xlim(lims)
% xlabel("$\varsigma_{\scriptscriptstyle{D},e}^\mathrm{true}$", ...
%        Interpreter="latex")
% ylabel("$180^\circ/\left(\pi\sqrt{\bar{\kappa}_{\scriptscriptstyle{D},e}}\right)$", ...
%        Interpreter="latex")
% drawnow;
% axis equal

relError = (varsigmaD - sigmaD_true) ./ sigmaD_true;

bins = cell(9,1);
lb = 1:9;
w = 1;

for i = 1:numel(lb)
    idx = sigmaD_true >= lb(i) & sigmaD_true < lb(i)+w;
    bins{i} = relError(idx);
end

tiledlayout(1,2,"TileSpacing","tight","Padding","tight")
nexttile
group = repelem(lb, cellfun(@numel, bins))';
values = vertcat(bins{:});

boxplot(values*100, group)

hold on;
yline(0);
ylim([-40,40])

xticks(1:9)
xticklabels("["+(1:9)+"$^\circ$,"+(2:10)+"$^\circ$]")
yticklabels(compose("$%g\\%%$", yticks))

ax = gca;
ax.TickLabelInterpreter = 'latex';
ax.XTickLabelRotation = 90;

xlabel("$\varsigma_{\scriptscriptstyle{D},e}^\mathrm{true}$ Window", ...
       Interpreter="latex")
ylabel("Signed Relative Error", Interpreter="latex")
title("Gold-YSZ Synthetic Data", Interpreter="latex")

%%

load("isouniex_data_corrupted.mat", "sigmaD_true");
load("isouniex_data_stats.mat", "kappa");

varsigmaD = rad2deg(1./sqrt(cat(5,kappa{:})));
sigmaD_true = rad2deg(cat(5, sigmaD_true{:}));

relError = (varsigmaD - sigmaD_true) ./ sigmaD_true;

bins = cell(9,1);
lb = 1:9;
w = 1;

for i = 1:numel(lb)
    idx = sigmaD_true >= lb(i) & sigmaD_true < lb(i)+w;
    bins{i} = relError(idx);
end

nexttile;
group = repelem(lb, cellfun(@numel, bins))';
values = vertcat(bins{:});

boxplot(values*100, group)

hold on;
yline(0);
ylim([-40,40])

xticks(1:9)
xticklabels("["+(1:9)+"$^\circ$,"+(2:10)+"$^\circ$]")
yticklabels(repmat(" ", size(yticklabels)))

ax = gca;
ax.TickLabelInterpreter = 'latex';
ax.XTickLabelRotation = 90;

xlabel("$\varsigma_{\scriptscriptstyle{D},e}^\mathrm{true}$ Window", ...
       Interpreter="latex")
title("Gold-Graphite Synthetic Data", Interpreter="latex")
