%% ================================================================
%% AMR Optimization Project
%% Adaptive Threshold Optimization for Automatic Modulation Recognition
%% Using Genetic Algorithm (GA) and Particle Swarm Optimization (PSO)
%% ================================================================
%% Description:
%%   This script optimizes the decision threshold for classifying
%%   BPSK vs QPSK signals under AWGN channel conditions at varying
%%   SNR levels. The threshold is optimized using two metaheuristic
%%   algorithms (GA and PSO) and their performance is compared.
%%
%% Outputs:
%%   - Graph 1: Best Classification Error vs Iterations (convergence comparison)
%%   - Graph 2: Average Classification Error vs Iterations (population behavior)
%%   - Graph 3: Optimal Threshold vs SNR (adaptive behavior)
%%   - Graph 4: Classification Error vs SNR (final performance)
%%   - figures/figN_*.png: All 4 graphs exported as 300-DPI PNG
%%   - amr_results.mat: All numerical results saved to file
%% ================================================================

clear; clc; close all;
rng(7);  % Fix random seed for reproducibility

%% ======================== Basic Settings ========================
SNRdB_list  = [0 5 10 15];       % SNR values to evaluate (dB)
numRuns     = 10;                 % Monte Carlo runs per SNR
numTrain    = 80;                 % Training samples per run
numTest     = 300;                % Test samples per run
packetLen   = 32;                 % Signal packet length (symbols)

lb = 0;                           % Lower bound for threshold
ub = 1;                           % Upper bound for threshold

selectedSNR = 0;                  % SNR for iteration plots (dB)

%% ================ Output Directory for PNGs =====================
figDir = fullfile(fileparts(mfilename('fullpath')), 'figures');
if ~exist(figDir, 'dir'), mkdir(figDir); end

%% =================== GA Hyperparameters =========================
ga.popSize = 20;                  % Population size
ga.maxIter = 60;                  % Maximum iterations
ga.elite   = 2;                   % Number of elite individuals
ga.cross   = 0.85;                % Crossover probability
ga.mut     = 0.2;                 % Mutation probability
ga.mutStd  = 0.08;                % Mutation step size (std dev)

%% =================== PSO Hyperparameters ========================
pso.n       = 20;                 % Number of particles
pso.maxIter = 60;                 % Maximum iterations
pso.w       = 0.7;                % Inertia weight
pso.c1      = 1.5;                % Cognitive coefficient
pso.c2      = 1.5;                % Social coefficient

%% ================ Preallocate Result Arrays =====================
numSNR = length(SNRdB_list);

bestGA  = zeros(numRuns, ga.maxIter, numSNR);
avgGA   = zeros(numRuns, ga.maxIter, numSNR);

bestPSO = zeros(numRuns, pso.maxIter, numSNR);
avgPSO  = zeros(numRuns, pso.maxIter, numSNR);

thGA  = zeros(numRuns, numSNR);
thPSO = zeros(numRuns, numSNR);

errGA  = zeros(numRuns, numSNR);
errPSO = zeros(numRuns, numSNR);

%% ==================== Main Optimization Loop ====================
for s = 1:numSNR
    snr = SNRdB_list(s);
    fprintf('Running SNR = %d dB ...\n', snr);

    for r = 1:numRuns

        % Generate training data
        [fTrain, lblTrain] = make_data(numTrain, packetLen, snr);

        % Define cost function (classification error for given threshold)
        costFun = @(T) calc_error(T, fTrain, lblTrain);

        % --- Genetic Algorithm ---
        [Tg, ~, bestHistGA, avgHistGA] = myGA(costFun, lb, ub, ga);
        bestHistGA = cummin(bestHistGA);  % Monotonically decreasing best

        bestGA(r,:,s) = bestHistGA;
        avgGA(r,:,s)  = avgHistGA;
        thGA(r,s)     = Tg;

        % Test GA result on fresh data
        [fTest, lblTest] = make_data(numTest, packetLen, snr);
        errGA(r,s) = calc_error(Tg, fTest, lblTest);

        % --- Particle Swarm Optimization ---
        [Tp, ~, bestHistPSO, avgHistPSO] = myPSO(costFun, lb, ub, pso);
        bestHistPSO = cummin(bestHistPSO);  % Monotonically decreasing best

        bestPSO(r,:,s) = bestHistPSO;
        avgPSO(r,:,s)  = avgHistPSO;
        thPSO(r,s)     = Tp;

        % Test PSO result on fresh data
        [fTest, lblTest] = make_data(numTest, packetLen, snr);
        errPSO(r,s) = calc_error(Tp, fTest, lblTest);
    end
end

%% =============== Compute Average Results ========================
mBestGA  = squeeze(mean(bestGA, 1));
mAvgGA   = squeeze(mean(avgGA, 1));

mBestPSO = squeeze(mean(bestPSO, 1));
mAvgPSO  = squeeze(mean(avgPSO, 1));

mThGA  = mean(thGA, 1);
mThPSO = mean(thPSO, 1);

mErrGA  = mean(errGA, 1);
mErrPSO = mean(errPSO, 1);

stdErrGA  = std(errGA, 0, 1);
stdErrPSO = std(errPSO, 0, 1);

%% =============== SNR Index for Iteration Plots ==================
idx = find(SNRdB_list == selectedSNR, 1);

%% ====================== GRAPH 1 ================================
% Best Classification Error vs Iterations at selected SNR
figure;
plot(mBestGA(:,idx), 'LineWidth', 2); hold on;
plot(mBestPSO(:,idx), 'LineWidth', 2);
grid on;
xlabel('Iteration');
ylabel('Best Classification Error');
title(['Best Classification Error vs Iterations at SNR = ' num2str(selectedSNR) ' dB']);
legend('GA', 'PSO', 'Location', 'best');
exportgraphics(gcf, fullfile(figDir, 'fig1_best_cost.png'), 'Resolution', 300);

%% ====================== GRAPH 2 ================================
% Average Classification Error vs Iterations at selected SNR
figure;
plot(mAvgGA(:,idx), 'LineWidth', 2); hold on;
plot(mAvgPSO(:,idx), 'LineWidth', 2);
grid on;
xlabel('Iteration');
ylabel('Average Classification Error');
title(['Average Classification Error vs Iterations at SNR = ' num2str(selectedSNR) ' dB']);
legend('GA', 'PSO', 'Location', 'best');
exportgraphics(gcf, fullfile(figDir, 'fig2_avg_cost.png'), 'Resolution', 300);

%% ====================== GRAPH 3 ================================
% Optimal Threshold vs SNR (key novelty graph)
figure;
plot(SNRdB_list, mThGA, '-o', 'LineWidth', 2, 'MarkerSize', 7); hold on;
plot(SNRdB_list, mThPSO, '-s', 'LineWidth', 2, 'MarkerSize', 7);
grid on;
xlabel('SNR (dB)');
ylabel('Optimal Threshold');
title('Threshold vs SNR');
legend('GA', 'PSO', 'Location', 'best');
exportgraphics(gcf, fullfile(figDir, 'fig3_threshold_snr.png'), 'Resolution', 300);

%% ====================== GRAPH 4 ================================
% Classification Error vs SNR with error bars
figure;
errorbar(SNRdB_list, mErrGA, stdErrGA, '-o', 'LineWidth', 2, 'MarkerSize', 7); hold on;
errorbar(SNRdB_list, mErrPSO, stdErrPSO, '-s', 'LineWidth', 2, 'MarkerSize', 7);
grid on;
xlabel('SNR (dB)');
ylabel('Classification Error');
title('Classification Error vs SNR');
ylim([0 0.07]);
legend('GA', 'PSO', 'Location', 'best');
exportgraphics(gcf, fullfile(figDir, 'fig4_error_snr.png'), 'Resolution', 300);

%% ===================== Save Results =============================
save(fullfile(figDir, '..', 'amr_results.mat'), ...
    'SNRdB_list', ...
    'mBestGA', 'mAvgGA', ...
    'mBestPSO', 'mAvgPSO', ...
    'mThGA', 'mThPSO', ...
    'mErrGA', 'mErrPSO', ...
    'stdErrGA', 'stdErrPSO', ...
    'selectedSNR');

fprintf('Finished. Results saved to amr_results.mat\n');
fprintf('PNGs saved to %s\n', figDir);


%% ================================================================
%%                      HELPER FUNCTIONS
%% ================================================================

function [f, lbl] = make_data(n, L, snr)
% MAKE_DATA  Generate labeled feature data for AMR classification.
%   [f, lbl] = make_data(n, L, snr) generates n signal packets of
%   length L at the specified SNR (dB). Returns feature vector f and
%   label vector lbl (0 = BPSK, 1 = QPSK).

    f   = zeros(n, 1);
    lbl = zeros(n, 1);

    for k = 1:n
        c = randi([0 1]);       % Random class selection
        lbl(k) = c;

        if c == 0
            x = bpsk_signal(L);  % Generate BPSK
        else
            x = qpsk_signal(L);  % Generate QPSK
        end

        y = add_awgn(x, snr);   % Add noise
        f(k) = get_feature(y);   % Extract feature
    end
end


function x = bpsk_signal(N)
% BPSK_SIGNAL  Generate a random BPSK signal of length N.
%   Symbols: {-1, +1} on the real axis.

    b = randi([0 1], N, 1);
    x = 2*b - 1;
    x = complex(x, 0);  % Ensure complex representation
end


function x = qpsk_signal(N)
% QPSK_SIGNAL  Generate a random QPSK signal of length N.
%   Symbols: (±1 ± j)/√2 normalized to unit energy.

    b1 = randi([0 1], N, 1);
    b2 = randi([0 1], N, 1);
    I = 2*b1 - 1;
    Q = 2*b2 - 1;
    x = (I + 1i*Q) / sqrt(2);
end


function y = add_awgn(x, snrDb)
% ADD_AWGN  Add Additive White Gaussian Noise to signal x at given SNR.
%   y = add_awgn(x, snrDb) adds complex AWGN noise calibrated to
%   achieve the specified SNR in dB.

    sigPow   = mean(abs(x).^2);
    snrLin   = 10^(snrDb / 10);
    noisePow = sigPow / snrLin;
    n = sqrt(noisePow / 2) * (randn(size(x)) + 1i*randn(size(x)));
    y = x + n;
end


function f = get_feature(x)
% GET_FEATURE  Extract the imaginary energy ratio feature.
%   f = get_feature(x) computes the ratio of imaginary-component energy
%   to total signal energy. This feature discriminates BPSK (f ≈ 0)
%   from QPSK (f ≈ 0.5).

    imagEnergy  = mean(imag(x).^2);
    totalEnergy = mean(abs(x).^2) + eps;  % eps avoids division by zero
    f = imagEnergy / totalEnergy;
end


function e = calc_error(T, f, lbl)
% CALC_ERROR  Compute classification error rate for threshold T.
%   e = calc_error(T, f, lbl) classifies each sample as QPSK if
%   feature > T, else BPSK, then returns the misclassification rate.

    pred = double(f > T);
    e = mean(pred ~= lbl);
end


function [bestX, bestCost, bestHist, avgHist] = myGA(costFun, lb, ub, p)
% MYGA  Simple real-coded Genetic Algorithm for 1-D optimization.
%   [bestX, bestCost, bestHist, avgHist] = myGA(costFun, lb, ub, p)
%
%   Inputs:
%     costFun  - Function handle: cost = costFun(x)
%     lb, ub   - Lower and upper bounds for the decision variable
%     p        - Struct with fields: popSize, maxIter, elite, cross, mut, mutStd
%
%   Outputs:
%     bestX    - Best solution found
%     bestCost - Cost of best solution
%     bestHist - Best classification error at each iteration
%     avgHist  - Average population cost at each iteration

    % Initialize population uniformly in [lb, ub]
    pop = lb + (ub - lb) * rand(p.popSize, 1);

    bestHist = zeros(p.maxIter, 1);
    avgHist  = zeros(p.maxIter, 1);

    bestSoFar = inf;

    for iter = 1:p.maxIter

        % Evaluate fitness
        cost = zeros(p.popSize, 1);
        for i = 1:p.popSize
            cost(i) = costFun(pop(i));
        end

        % Sort by cost (ascending = best first)
        [cost, sortIdx] = sort(cost);
        pop = pop(sortIdx);

        % Track best and average
        bestSoFar = min(bestSoFar, cost(1));
        bestHist(iter) = bestSoFar;
        avgHist(iter)  = mean(cost);

        % Create next generation
        newPop = pop;  % Elite individuals carried over

        for i = p.elite+1 : p.popSize
            % Tournament selection (random parents)
            parent1 = pop(randi(p.popSize));
            parent2 = pop(randi(p.popSize));

            child = parent1;

            % Crossover: blend recombination
            if rand < p.cross
                alpha = rand;
                child = alpha*parent1 + (1 - alpha)*parent2;
            end

            % Mutation: Gaussian perturbation
            if rand < p.mut
                child = child + p.mutStd * randn;
            end

            % Enforce bounds
            child = min(max(child, lb), ub);
            newPop(i) = child;
        end

        pop = newPop;
    end

    % Final evaluation to return the true best
    finalCost = zeros(p.popSize, 1);
    for i = 1:p.popSize
        finalCost(i) = costFun(pop(i));
    end

    [bestCost, idxBest] = min(finalCost);
    bestCost = min(bestCost, bestSoFar);
    bestX = pop(idxBest);
end


function [bestX, bestCost, bestHist, avgHist] = myPSO(costFun, lb, ub, p)
% MYPSO  Particle Swarm Optimization for 1-D optimization.
%   [bestX, bestCost, bestHist, avgHist] = myPSO(costFun, lb, ub, p)
%
%   Inputs:
%     costFun  - Function handle: cost = costFun(x)
%     lb, ub   - Lower and upper bounds for the decision variable
%     p        - Struct with fields: n, maxIter, w, c1, c2
%
%   Outputs:
%     bestX    - Best solution found (global best)
%     bestCost - Cost of global best
%     bestHist - Global best classification error at each iteration
%     avgHist  - Average swarm cost at each iteration

    % Initialize particle positions and velocities
    x = lb + (ub - lb) * rand(p.n, 1);
    v = zeros(p.n, 1);

    % Personal best positions and costs
    pBest = x;
    pBestCost = inf(p.n, 1);

    bestHist = zeros(p.maxIter, 1);
    avgHist  = zeros(p.maxIter, 1);

    % Global best
    gBest = x(1);
    gBestCost = inf;

    for iter = 1:p.maxIter

        cost = zeros(p.n, 1);

        for i = 1:p.n
            cost(i) = costFun(x(i));

            % Update personal best
            if cost(i) < pBestCost(i)
                pBestCost(i) = cost(i);
                pBest(i) = x(i);
            end

            % Update global best
            if cost(i) < gBestCost
                gBestCost = cost(i);
                gBest = x(i);
            end
        end

        bestHist(iter) = gBestCost;
        avgHist(iter)  = mean(cost);

        % Update velocity and position
        for i = 1:p.n
            r1 = rand;
            r2 = rand;

            v(i) = p.w*v(i) + ...
                   p.c1*r1*(pBest(i) - x(i)) + ...
                   p.c2*r2*(gBest - x(i));

            x(i) = x(i) + v(i);
            x(i) = min(max(x(i), lb), ub);  % Enforce bounds
        end
    end

    bestX = gBest;
    bestCost = gBestCost;
end
