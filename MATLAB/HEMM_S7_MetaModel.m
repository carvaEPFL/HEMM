%% METAPOPULATION MODEL - fish dynamics computation

%% Compute abundances
for yrs = 1:years
    % Spawning and density dependence parameters
        if yrs==1 
            spawn       = SM' * (F * IC_n2(:) / 2);
            density_dep = exp(-(IC_n0(:) + IC_n1(:) + IC_n2(:) ) ./ CCQ(:,1,i_Kfr));
        else
            spawn       = SM' * (F * n2_month(:,(yrs-2)*12+8,i_Kfr) / 2);
            density_dep = exp(-(n0_month(:,(yrs-1)*12,i_Kfr) + n1_month(:,(yrs-1)*12,i_Kfr) + n2_month(:,(yrs-1)*12,i_Kfr)) ./ CCQ(:,1,i_Kfr));
        end
    for i_m = 1:SpawnEnd % Spawning season
        if yrs==1 && i_m==1
            [n0_month(:,(yrs-1)*12+i_m,i_Kfr),n0_Flux_month(:,(yrs-1)*12+i_m,i_Kfr)] = HEMM_FishDynamics(mu0, l0(:,i_m), DP0.(['M',num2str(i_m)]), [0 len_mon(i_m)], spawn .* sigma0 .* density_dep,DynType); %#ok<*SAGROW>
            [n1_month(:,(yrs-1)*12+i_m,i_Kfr),n1_Flux_month(:,(yrs-1)*12+i_m,i_Kfr)] = HEMM_FishDynamics(mu1, l1(:,i_m), DP1.(['M',num2str(i_m)]), [0 len_mon(i_m)], IC_n0(:),DynType);
            [n2_month(:,(yrs-1)*12+i_m,i_Kfr),n2_Flux_month(:,(yrs-1)*12+i_m,i_Kfr)] = HEMM_FishDynamics(mu2, l2(:,i_m), DP2.(['M',num2str(i_m)]), [0 len_mon(i_m)], IC_n1(:),DynType);
        elseif i_m==1
            [n0_month(:,(yrs-1)*12+i_m,i_Kfr),n0_Flux_month(:,(yrs-1)*12+i_m,i_Kfr)] = HEMM_FishDynamics(mu0, l0(:,i_m), DP0.(['M',num2str(i_m)]), [0 len_mon(i_m)], spawn .* sigma0 .* density_dep,DynType);
            [n1_month(:,(yrs-1)*12+i_m,i_Kfr),n1_Flux_month(:,(yrs-1)*12+i_m,i_Kfr)] = HEMM_FishDynamics(mu1, l1(:,i_m), DP1.(['M',num2str(i_m)]), [0 len_mon(i_m)], n0_month(:,(yrs-1)*12,i_Kfr),DynType);
            [n2_month(:,(yrs-1)*12+i_m,i_Kfr),n2_Flux_month(:,(yrs-1)*12+i_m,i_Kfr)] = HEMM_FishDynamics(mu2, l2(:,i_m), DP2.(['M',num2str(i_m)]), [0 len_mon(i_m)], n1_month(:,(yrs-1)*12,i_Kfr) + n2_month(:,(yrs-1)*12,i_Kfr),DynType);
        else
            [n0_month(:,(yrs-1)*12+i_m,i_Kfr),n0_Flux_month(:,(yrs-1)*12+i_m,i_Kfr)] = HEMM_FishDynamics(mu0, l0(:,i_m), DP0.(['M',num2str(i_m)]), [0 len_mon(i_m)], n0_month(:,(yrs-1)*12+i_m-1,i_Kfr),DynType);
            [n1_month(:,(yrs-1)*12+i_m,i_Kfr),n1_Flux_month(:,(yrs-1)*12+i_m,i_Kfr)] = HEMM_FishDynamics(mu1, l1(:,i_m), DP1.(['M',num2str(i_m)]), [0 len_mon(i_m)], n1_month(:,(yrs-1)*12+i_m-1,i_Kfr),DynType);
            [n2_month(:,(yrs-1)*12+i_m,i_Kfr),n2_Flux_month(:,(yrs-1)*12+i_m,i_Kfr)] = HEMM_FishDynamics(mu2, l2(:,i_m), DP2.(['M',num2str(i_m)]), [0 len_mon(i_m)], n2_month(:,(yrs-1)*12+i_m-1,i_Kfr),DynType);
        end
    end
    
    for i_m = SpawnEnd+1:12 % Growth season
        % timestep = len_mon_timestep_spaw(i_m:i_m+1)-len_mon_timestep_spaw(i_m); %duration of i_m_th month
        [n0_month(:,(yrs-1)*12+i_m,i_Kfr),n0_Flux_month(:,(yrs-1)*12+i_m,i_Kfr)] = HEMM_FishDynamics(mu0, l0(:,i_m), DP0.(['M',num2str(i_m)]), [0 len_mon(i_m)], n0_month(:,(yrs-1)*12+i_m-1,i_Kfr),DynType);
        [n1_month(:,(yrs-1)*12+i_m,i_Kfr),n1_Flux_month(:,(yrs-1)*12+i_m,i_Kfr)] = HEMM_FishDynamics(mu1, l1(:,i_m), DP1.(['M',num2str(i_m)]), [0 len_mon(i_m)], n1_month(:,(yrs-1)*12+i_m-1,i_Kfr),DynType);
        [n2_month(:,(yrs-1)*12+i_m,i_Kfr),n2_Flux_month(:,(yrs-1)*12+i_m,i_Kfr)] = HEMM_FishDynamics(mu2, l2(:,i_m), DP2.(['M',num2str(i_m)]), [0 len_mon(i_m)], n2_month(:,(yrs-1)*12+i_m-1,i_Kfr),DynType);
    end

    % Average abundance per year at each node
        n0_year(:,yrs,i_Kfr) = mean(n0_month(:,(yrs-1)*12+1:yrs*12,i_Kfr),2);
        n1_year(:,yrs,i_Kfr) = mean(n1_month(:,(yrs-1)*12+1:yrs*12,i_Kfr),2);
        n2_year(:,yrs,i_Kfr) = mean(n2_month(:,(yrs-1)*12+1:yrs*12,i_Kfr),2);
    
    % Total abundance per year
        n0_tot(1,yrs,i_Kfr) = sum(n0_year(:,yrs,i_Kfr));
        n1_tot(1,yrs,i_Kfr) = sum(n1_year(:,yrs,i_Kfr));
        n2_tot(1,yrs,i_Kfr) = sum(n2_year(:,yrs,i_Kfr));

    % Average flux per year at each node
        n0_Flux_year(:,yrs,i_Kfr) = mean(n0_Flux_month(:,(yrs-1)*12+1:yrs*12,i_Kfr),2);
        n1_Flux_year(:,yrs,i_Kfr) = mean(n1_Flux_month(:,(yrs-1)*12+1:yrs*12,i_Kfr),2);
        n2_Flux_year(:,yrs,i_Kfr) = mean(n2_Flux_month(:,(yrs-1)*12+1:yrs*12,i_Kfr),2);
end
