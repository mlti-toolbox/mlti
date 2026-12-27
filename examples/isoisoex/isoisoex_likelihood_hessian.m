function isoisoex_likelihood_hessian(trialNum)
bw = 1.8;
blw = 0.5;
grid_color = 0.5;
grid_bold = 0.1;
gw = 0.25;
sc = .4;

load("results/isoisoex_MAP_results_"+sprintf('%03d', trialNum)+".mat", "hessian", "x");
lims = [0.5,34.5];
post_hess = hessian;

obj_fun = @(x) format4optim( ...
    @(xi) joint_prior( ...
        xi(1:7), ...
        xi(8:14), ...
        xi(15), ...
        xi(16:22), ...
        xi(23:29), ...
        xi(30), ...
        xi(31:34) ...
    ), x ...
);
prior_hess = central_diff_hessian(@(x) obj_fun(x), x, 1e-4);
like_hess = post_hess - prior_hess;
prior_hess = sign(prior_hess).*log(abs(prior_hess)+1);
like_hess = sign(like_hess).*log(abs(like_hess)+1);
post_hess = sign(post_hess).*log(abs(post_hess)+1);

tiledlayout(1,3,"TileSpacing","tight","Padding","tight");
nexttile;
h = imagesc(prior_hess);
set(gca, 'Color', 'w');
h.AlphaData = abs(prior_hess) > 1e-8;
axis equal
xlim(lims)
ylim(lims)
title("Prior", Interpreter="latex")
for i = [0.5,7.5,15.5,22.5]
    drawbrace([0.5,i],[0.5,i+7],bw, Linewidth=blw, Color='k')
end
drawbrace([0.5,29.5],[0.5,30.5],bw, Linewidth=blw, Color='k')
drawbrace([0.5,14.5],[0.5,15.5],bw, Linewidth=blw, Color='k')
drawbrace([0.5,30.5],[0.5,34.5],bw, Linewidth=blw, Color='k')
ax = gca;
ax.YAxis.TickLabelGapMultiplier = sc;
yticks([4,11,15,19,26,30,32.5])
yticklabels(["$\ln{k_f}(\mathbf{T})$","$\ln{C_f}(\mathbf{T})$","$\ln{h_f}$","$\ln{k_s}(\mathbf{T})$","$\ln{C_s}(\mathbf{T})$","$\ln{\kappa_{\scriptscriptstyle{T}}}$","$\ln{\mathbf{\ell}}$"])

nexttile;
h = imagesc(like_hess);
set(gca, 'Color', 'w');
h.AlphaData = abs(like_hess) > 1e-8;
title("Likelihood", Interpreter="latex")
yticklabels([])

nexttile;
h = imagesc(post_hess);
set(gca, 'Color', 'w');
h.AlphaData = abs(post_hess) > 1e-8;
title("Posterior", Interpreter="latex")
yticklabels(repmat(" ", numel(yticklabels), 1))

cb = colorbar;
cb.Layout.Tile = 'east';
cbticks = [-10.^(8:-1:1), 0, 10.^(1:8)];
cb.Ticks = sign(cbticks).*log(abs(cbticks)-1);
cb.TickLabels = "$" + ["-10^" + (8:-1:1), 0, "10^" + (1:8)] + "$";
cb.TickLabelInterpreter = "latex";
for j = 1:3
    nexttile(j)
    ax = gca();
    axis xy
    ax.TickLabelInterpreter = 'latex';
    ax.TickLength = [0 0];
    ax.Clipping = "off";
    axis equal
    xlim(lims)
    ylim(lims)
    clim([-log(1e8-1), log(1e8-1)])
    colormap(flipud(brewermap([],'RdBu')));
    xline(0.5:34.5, Color=grid_color*ones(3,1), LineWidth=gw)
    yline(0.5:34.5, Color=grid_color*ones(3,1), LineWidth=gw)
    xline([0.5,7.5,14.5,15.5,22.5,29.5,30.5,34.5], Color=grid_bold*ones(3,1), LineWidth=gw)
    yline([0.5,7.5,14.5,15.5,22.5,29.5,30.5,34.5], Color=grid_bold*ones(3,1), LineWidth=gw)
    for i = [0.5,7.5,15.5,22.5]
        drawbrace([i+7,0.5],[i,0.5],bw, Linewidth=blw, Color='k')
    end
    drawbrace([34.5,0.5],[30.5,0.5],bw, Linewidth=blw, Color='k')
    xticks([4,11,15,19,26,30,32.5])
    xtickangle(90)
    ax.XAxis.TickLabelGapMultiplier = sc;
    xticklabels(["$\ln{k_f}(\mathbf{T})$","$\ln{C_f}(\mathbf{T})$","$\ln{h_f}$","$\ln{k_s}(\mathbf{T})$","$\ln{C_s}(\mathbf{T})$","$\ln{\kappa_{\scriptscriptstyle{T}}}$","$\ln{\mathbf{\ell}}$"])
drawbrace([30.5,0.5],[29.5,0.5],bw, Linewidth=blw, Color='k')
drawbrace([15.5,0.5],[14.5,0.5],bw, Linewidth=blw, Color='k')
end

end

function psi = joint_prior(lnkf, lnCf, lnhf, lnks, lnCs, lnkappaT, lnell)
    %% DATA
    T = (300:100:900)';

    %% PRIOR PARAMS
    consts = load("isoisoex_constants.mat");
    mu_lnkf        = consts.mu_lnkf        * ones(size(lnkf));
    sigma_lnkf     = consts.sigma_lnkf     * ones(size(lnkf));
    mu_lnCf        = consts.mu_lnCf        * ones(size(lnCf));
    sigma_lnCf     = consts.sigma_lnCf     * ones(size(lnCf));
    mu_lnhf        = consts.mu_lnhf        * ones(size(lnhf));
    sigma_lnhf     = consts.sigma_lnhf     * ones(size(lnhf));
    mu_lnks        = consts.mu_lnks        * ones(size(lnks));
    sigma_lnks     = consts.sigma_lnks     * ones(size(lnks));
    mu_lnCs        = consts.mu_lnCs        * ones(size(lnCs));
    sigma_lnCs     = consts.sigma_lnCs     * ones(size(lnCs));
    mu_lnkappaT    = consts.mu_lnkappaT    * ones(size(lnkappaT));
    sigma_lnkappaT = consts.sigma_lnkappaT * ones(size(lnkappaT));
    mu_lnell       = consts.mu_lnell       * ones(size(lnell));
    sigma_lnell    = consts.sigma_lnell    * ones(size(lnell));

    %% PRIOR FUNCTIONS
    % Ψ(θ)
    psi_lnell = nln(lnell, mu_lnell, sigma_lnell, true);

    % Ψ(lnkf|θ1)
    psi_lnkf = nl_mvn_cov(lnkf, mu_lnkf, ...
        RBFKernel(T,T,log(sigma_lnkf),log(sigma_lnkf),lnell(1)));
    
    % Ψ(lnCf|θ2)
    psi_lnCf = nl_mvn_cov(lnCf, mu_lnCf, ...
        RBFKernel(T,T,log(sigma_lnCf),log(sigma_lnCf),lnell(2)));
    
    % Ψ(lnks|θ3)
    psi_lnks = nl_mvn_cov(lnks, mu_lnks, ...
        RBFKernel(T,T,log(sigma_lnks),log(sigma_lnks),lnell(3)));
    
    % Ψ(lnCs|θ4)
    psi_lnCs = nl_mvn_cov(lnCs, mu_lnCs, ...
        RBFKernel(T,T,log(sigma_lnCs),log(sigma_lnCs),lnell(4)));
    
    % Ψ(lnhf)
    psi_lnhf = nln(lnhf, mu_lnhf, sigma_lnhf);
    
    % Ψ(lnkappaT)
    psi_lnkappaT = nln(lnkappaT, mu_lnkappaT, sigma_lnkappaT);
    
    psi = sum_nl_probs( ...
        psi_lnell, psi_lnkf, psi_lnCf, psi_lnhf, ...
        psi_lnks, psi_lnCs, psi_lnkappaT ...
    );
end