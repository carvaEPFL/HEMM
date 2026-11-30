% Compute the altered flow regime based on the coefficient K_fr

%% Altered flow regime
    Qlim   = quantile(Qdayly_network, 0.66,2); % Qlim = Q240
    Qmin   = quantile(Qdayly_network, 0.05,2); % Qmin = Q347
    if K_fr > 0
        Qavg   = full(K_fr * Month_HF .* Qlim + Month_LF .* Qmin);
    elseif K_fr < 0
        % K_fr=-1 in the main script
        Qavg   = repmat(Qmin,1,12); 
        Month_HF = sparse(repmat([0 0 0 0 0 0 0 0 0 0 0 0],n_nodes,1));
        Month_LF = sparse(repmat([1 1 1 1 1 1 1 1 1 1 1 1],n_nodes,1));
    end
    if ModelType == 0 %for Original model - HF-LF periods are fixed
        Month_HF = sparse(repmat([1 1 1 1 0 0 0 0 1 1 1 1],n_nodes,1));
        Month_LF = sparse(repmat([0 0 0 0 1 1 1 1 0 0 0 0],n_nodes,1));
    end        
    % store variables for plot purposes
    if exist('Plot_FlowRegime','var') && Plot_FlowRegime
        Qavg_plot(:,:,i_Kfr) = Qavg;
    end

%% Spawning distance depends on LF or HF conditions - Activate type-2 barriers in case of LF during spawning season
    if Barriers_with_hydro == 1 && exist('Spawning_with_hydro','var') && Spawning_with_hydro==1 && Month_LF(1)==1
        % Sm matrix is computed again based on Dspawn distances (Type-2 barriers active)
        SM = repmat(Spawning_suitability',n_nodes,1).* exp(-D_spawn/DD);
        SM = SM ./ repmat(sum(SM,2),1,n_nodes); % Normalization along the rows
    end

%% Carrying capacity based on variable Habitat size
    if exist('CC_with_hydro','var') && CC_with_hydro == 1
        Qmax_nat   = max(Qmean_nat,[],2);
        CCQ(:,:,i_Kfr) = repmat(CC,1,12) .* (1 - abs(Qavg-Qmean_nat)./Qmax_nat);
    else
        CCQ = repmat(CC,1,12,length(Kfr));
    end

