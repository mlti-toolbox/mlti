function graphite_1pt_MAP(x0, options)
data = load("graphite_data_stats_1pt.mat");
data.T = 300;

checkpointDir = "checkpoints";
if ~exist(checkpointDir, 'dir')
    mkdir(checkpointDir);
end

resultsDir = "results";
if ~exist(resultsDir, 'dir')
    mkdir(resultsDir);
end
consts = load("graphite_constants.mat");
if nargin < 1 || isempty(x0)
    rng("shuffle");
    lnkf = normrnd(consts.mu_lnkf, consts.sigma_lnkf);
    lnCf = normrnd(consts.mu_lnCf, consts.sigma_lnCf);
    lnhf = normrnd(consts.mu_lnhf, consts.sigma_lnhf);
    lnks_perp = normrnd(consts.mu_lnks_perp, consts.sigma_lnks_perp);
    lnCs = normrnd(consts.mu_lnCs, consts.sigma_lnCs);
    lnkappaT = normrnd(consts.mu_lnkappaT, consts.sigma_lnkappaT);

    x0 = [lnkf; lnCf; lnhf; lnks_perp; lnCs; lnkappaT];
end

if nargin < 2 || isempty(options)
    options = optimoptions("fminunc", Display="iter-detailed", ...
        SpecifyObjectiveGradient=true, ...
        FiniteDifferenceType="central", ...
        StepTolerance=1e-10, FunctionTolerance=1e-10, ...
        MaxFunctionEvaluations=1e4, Algorithm="quasi-newton");
end
% nl_posterior(lnkf, lnCf, lnhf, lnks, lnCs, lnkappaT, lnell, data, x_max)
obj_fun = @(x, x_max) format4optim( ...
    @(xi) nl_posterior( ...
        xi(1), xi(2), xi(3), xi(4), xi(5), xi(6), ...
        ones(4,1), data, x_max ...
    ), x ...
);

% x_max = calculate_x_max(x0(4), x0(5), x0(6), data.f, data.Xprobe);
% [~, err] = checkGradients(@(x) obj_fun(x, x_max), x0, options, "Display","on");
% [~, constraint_err] = checkGradients(nonlcon_check, x0, options, "Display","on");

err = NaN;
constraint_err = NaN;

[x,fval,exitflag,output,grad] = fminunc( ...
    @(x) obj_fun(x, []), x0, options);

save(fullfile(checkpointDir, "graphite_1pt_MAP_results_" ...
    + string(datetime("now", Format="uuuuMMdd'T'HHmmss")) ...
    + ".mat"), "x0", "x", "err", "fval", ...
    "exitflag", "output", "grad", "constraint_err" ...
);
save(fullfile(resultsDir, "graphite_1pt_MAP_results.mat"), ...
    "x0", "x", "err", "fval", ...
    "exitflag", "output", "grad", "constraint_err" ...
);

if exitflag < 1
    grad = NaN;
    hessian = NaN;
else
    x_max = calculate_x_max(x(4), x(5), data.f, data.Xprobe);
    [fval, grad] = obj_fun(x, x_max);
    hessian = central_diff_hessian(@(x) obj_fun(x, x_max), x, 1e-4);
end

save(fullfile(checkpointDir, "graphite_1pt_MAP_results_" ...
    + string(datetime("now", Format="uuuuMMdd'T'HHmmss")) ...
    + ".mat"), "x0", "x", "err", "fval", ...
    "exitflag", "output", "grad", "hessian", "constraint_err" ...
);
save(fullfile(resultsDir, "graphite_1pt_MAP_results.mat"), "x0", "x", "err", "fval", ...
    "exitflag", "output", "grad", "hessian", "constraint_err" ...
);

lnaf = consts.lnaf;
lnas = consts.lnas;
logitRf = consts.logitRf;
logitRs = consts.logitRs;
lnRth = consts.lnRth;

Sxx = data.Sxx;
Syy = data.Syy;
P = consts.P;

x_max = calculate_x_max(x(4), x(5), data.f, data.Xprobe);
%% LIKELIHOOD
% Ψ(ϕ|x)
T0tilde = ForwardModel("iso", "iso", true).solve( ...
    {x(1)}, {}, x(2), lnaf, logitRf, x(3), ...
    {x(4)},  {},  x(5), lnas, logitRs, [], ...
    lnRth, Sxx, Syy, 0, P, data.f, x_max, 160, data.Xprobe ...
);
plot(data.f, squeeze(angle(T0tilde)))

if ~isequal(x, x0) && (any(isnan(hessian), 'all') || min(eig(hessian)) < 0 || max(abs(grad)) > 1e-2 || exitflag < 1)
    if exitflag < 1 || options.Algorithm == "interior-point"
        options.Algorithm = "sqp";
        options.MaxFunctionEvaluations=500;
    else
        options.Algorithm = "interior-point";
        options.MaxFunctionEvaluations=75;
    end
    graphite_MAP(x, options)
end
end

function x_max = calculate_x_max(lnks, lnCs, f, Xprobe)
    Ds = exp(get_val(lnks)-get_val(lnCs)); % mm^2/s
    Lths = sqrt(reshape(Ds,1,1,[]) ./ pi ./ reshape(f,1,1,1,1,[])); % um
    x_max = max(10*max(sqrt(sum(Xprobe.^2, 2))), 2*Lths);
end

function psi = nl_posterior(lnkf, lnCf, lnhf, lnks, lnCs, lnkappaT, lnell, data, x_max)
    %% DATA
    T = data.T;
    f = reshape(data.f, 1,1,1,1,[]);
    Xprobe = data.Xprobe; 
    Nx = 160;

    %% PRIOR PARAMS
    consts = load("graphite_constants.mat");
    mu_lnkf        = consts.mu_lnkf        * ones(size(lnkf));
    sigma_lnkf     = consts.sigma_lnkf     * ones(size(lnkf));
    mu_lnCf        = consts.mu_lnCf        * ones(size(lnCf));
    sigma_lnCf     = consts.sigma_lnCf     * ones(size(lnCf));
    mu_lnhf        = consts.mu_lnhf        * ones(size(lnhf));
    sigma_lnhf     = consts.sigma_lnhf     * ones(size(lnhf));
    mu_lnks        = consts.mu_lnks_perp        * ones(size(lnks));
    sigma_lnks     = consts.sigma_lnks_perp     * ones(size(lnks));
    mu_lnCs        = consts.mu_lnCs        * ones(size(lnCs));
    sigma_lnCs     = consts.sigma_lnCs     * ones(size(lnCs));
    mu_lnkappaT    = consts.mu_lnkappaT    * ones(size(lnkappaT));
    sigma_lnkappaT = consts.sigma_lnkappaT * ones(size(lnkappaT));

    %% PRIOR FUNCTIONS
    % Ψ(lnkf)
    psi_lnkf = nl_mvn_cov(lnkf, mu_lnkf, ...
        RBFKernel(T,T,log(sigma_lnkf),log(sigma_lnkf),1));
    
    % Ψ(lnCf)
    psi_lnCf = nl_mvn_cov(lnCf, mu_lnCf, ...
        RBFKernel(T,T,log(sigma_lnCf),log(sigma_lnCf),1));
    
    % Ψ(lnks)
    psi_lnks = nl_mvn_cov(lnks, mu_lnks, ...
        RBFKernel(T,T,log(sigma_lnks),log(sigma_lnks),1));
    
    % Ψ(lnCs)
    psi_lnCs = nl_mvn_cov(lnCs, mu_lnCs, ...
        RBFKernel(T,T,log(sigma_lnCs),log(sigma_lnCs),1));
    
    % Ψ(lnhf)
    psi_lnhf = nln(lnhf, mu_lnhf, sigma_lnhf);
    
    % Ψ(lnkappaT)
    psi_lnkappaT = nln(lnkappaT, mu_lnkappaT, sigma_lnkappaT);
    
    %% OTHER DETERMINISTIC PARAMS
    lnaf = consts.lnaf;
    lnas = consts.lnas;
    logitRf = consts.logitRf;
    logitRs = consts.logitRs;
    lnRth = consts.lnRth;

    Sxx = data.Sxx;
    Syy = data.Syy;
    P = consts.P;

    if isempty(x_max)
        x_max = calculate_x_max(lnks, lnCs, f, Xprobe);
    end

    %% LIKELIHOOD
    % Ψ(ϕ|x)
    T0tilde = ForwardModel("iso", "iso", true).solve( ...
        {lnkf}, {}, lnCf, lnaf, logitRf, lnhf, ...
        {lnks},  {},  lnCs, lnas, logitRs, [], ...
        lnRth, Sxx, Syy, 0, P, f, x_max, Nx, Xprobe ...
    );
    psi_nll = nll_phase(reshape(data.mu,1,1,1,[]), reshape(phase(T0tilde),1,1,1,[]), exp(lnkappaT), reshape(data.kappa_mu,1,1,1,[]), true);
    
    %% POSTERIOR
    psi = sum_nl_probs( ...
        psi_lnkf, psi_lnCf, psi_lnhf, ...
        psi_lnks, psi_lnCs, psi_lnkappaT, psi_nll ...
    );
end