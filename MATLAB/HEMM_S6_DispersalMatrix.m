%% Movement parameters, bias, probability and Dispersal Matrix

%% Compute HSI
if (exist('Dispersal_with_HSI','var') && Dispersal_with_HSI) || (exist('Bias_with_HSI','var') && Bias_with_HSI)
    for k = 1:length(age_classes)
        age_class = age_classes{k}; % Current age class
        % Compute HSI for the current age class  
            for i = 1:size(Qavg, 1)
                for j = 1:size(Qavg, 2)
                    % Directly store the function outputs in the respective matrices  
                    % eval(['[HSIgm_' age_class '(i,j), HSIU_' age_class '(i,j), HSIH_' age_class '(i,j), H_' age_class '(i,j), U_' age_class '(i,j)] = HSIcomp(age_class, B(i), n(i), Qavg(i,j), s(i));']);
                    eval(['[HSI_' age_class '(i,j)] = HSIcomp_GC(age_class, Width(i), Manning(i), Qavg(i,j), slope(i));']);
                end
            end
    end
end

%% Reduce the monthly-averaged dispersal rate based on the occurrence of very low or very high flows
if exist('Dispersal_with_hydro','var') && Dispersal_with_hydro 
    % Quantiles of extreme events for dispersal rate correction (same values for each node and the whole year)
        Qmin   = quantile(Qdayly_network, 0.05,2); % Qmax = Q347
        Qmax   = quantile(Qdayly_network, 0.95,2); % Qmin = Q18
    % Probability for dispersal rate correction
        Pmin = zeros(n_nodes,length(len_mon)); % Probability of having a daily discharge below Q347 for each month
        Pmax = zeros(n_nodes,length(len_mon)); % Probability of having a daily discharge above Q18 for each month
        for j = 1 : length(len_tot)-1            
            Pmin(:,j) = (sum(Qdayly_network(:,len_tot(j)+1:len_tot(j+1)) <= Qmin(:),2))/(len_mon(j));
            Pmax(:,j) = (sum(Qdayly_network(:,len_tot(j)+1:len_tot(j+1)) >= Qmax(:),2))/(len_mon(j));
            correction_factor = 1 - (Pmin + Pmax); 
        end
    % Dispersal rate [day^-1] corrected with hydrology - extreme events
        l0 = ones(n_nodes,1) * l0_0 .* correction_factor;        
        l1 = ones(n_nodes,1) * l1_0 .* correction_factor;   
        l2 = ones(n_nodes,1) * l2_0  .* correction_factor;
else
    l0 = ones(n_nodes, length(len_mon)) * l0_0;      
    l1 = ones(n_nodes, length(len_mon)) * l1_0; 
    l2 = ones(n_nodes, length(len_mon)) * l2_0;
end

%% Change the monthly-averaged dispersal rate based on the local HSI 
% logistic curve for correction coefficient: l = l0 * B_l / (1 + A_l * K_l^(-(HSI-HSI_0))
if exist('Dispersal_with_HSI','var') && Dispersal_with_HSI
    syms k
    K_l = solve(k^(-HSImin + HSI0) - k^(-HSImax + HSI0) * kLmin/kLmax * (1 - kLmax)/(1 - kLmin) - (1 - kLmin/kLmax)/( 1 - kLmin)==0,k);
    K_l = double(min(K_l)); clear k
    A_l = (kLmax - 1)/(1 - kLmax * K_l^-(HSImin - HSI0));
    B_l = 1 + A_l;
    
    l1 = l1 .*  B_l./(1 + A_l .* K_l.^-(HSI_juv - HSI0)); %adjusted dispersal rate for juveniles
    l2 = l2 .*  B_l./(1 + A_l .* K_l.^-(HSI_adu - HSI0)); %adjusted dispersal rate for adults
end

%% Compute bias for juveniles and adults
% if not activated, bias matrix are already calculated in the preallocation script
% no bias for fry/alevin
if exist('Bias_with_HSI','var') && Bias_with_HSI
    % Juveniles
        b1_up_1((up_nodes(:,1)~=0),:) = -sign(b1) * bM1 ./ (1 + ((bM1 - bm1) / bm1) .* k1 .^ ((HSI_juv(up_nodes(up_nodes(:,1)~=0,1),:) ./ HSI_juv(up_nodes(:,1)~=0,:)).^ a1));
        b1_up_2((up_nodes(:,2)~=0),:) = -sign(b1) * bM1 ./ (1 + ((bM1 - bm1) / bm1) .* k1 .^ ((HSI_juv(up_nodes(up_nodes(:,2)~=0,2),:) ./ HSI_juv(up_nodes(:,2)~=0,:)).^ a1));
        b1_down((down_node~=0),:)     = sign(b1) * bM1 ./ (1 + ((bM1 - bm1) / bm1) .* k1 .^ ((HSI_juv(down_node(down_node~=0),:) ./ HSI_juv(down_node~=0,:)).^ a1));
        b1_down((up_nodes(:,1)==0),:) = 2 * b1;
        b1_down((up_nodes(:,2)==0),:) = 2 * b1;
    % Adult
        b2_up_1((up_nodes(:,1)~=0),:) = -sign(b2) * bM2 ./ (1 + ((bM2 - bm2) / bm2) .* k2 .^ ((HSI_adu(up_nodes(up_nodes(:,1)~=0,1),:) ./ HSI_adu(up_nodes(:,1)~=0,:)).^ a2));
        b2_up_2((up_nodes(:,2)~=0),:) = -sign(b2) * bM2 ./ (1 + ((bM2 - bm2) / bm2) .* k2 .^ ((HSI_adu(up_nodes(up_nodes(:,2)~=0,2),:) ./ HSI_adu(up_nodes(:,2)~=0,:)).^ a2));
        b2_down((down_node~=0),:)     = sign(b2) * bM2 ./ (1 + ((bM2 - bm2) / bm2) .* k2 .^ ((HSI_adu(down_node(down_node~=0),:) ./ HSI_adu(down_node~=0,:)).^ a2));
        b2_down((up_nodes(:,1)==0),:) = 2 * b2;
        b2_down((up_nodes(:,2)==0),:) = 2 * b2;
end

%% Compute probability of going downstream or upstream for age classes
    P0_down = 0.5 - b0_down/2;
    P1_down = 0.5 - b1_down/2;
    P2_down = 0.5 - b2_down/2;

    if ModelType == 1
        P0_up_1 = 0.25 + b0_up_1;
        P0_up_2 = 0.25 + b0_up_2;
        P0_up_1(up_nodes(:,1)==0,:) = 0 ; %reset probability for most US nodes
        P0_up_2(up_nodes(:,2)==0,:) = 0 ; %reset probability for most US nodes
        P0_down(down_node==0,:)     = 0 ; %reset probability for most DS nodes
    
        P1_up_1 = 0.25 + b1_up_1;
        P1_up_2 = 0.25 + b1_up_2;
        P1_up_1(up_nodes(:,1)==0,:) = 0 ; %reset probability for most US nodes
        P1_up_2(up_nodes(:,2)==0,:) = 0 ; %reset probability for most US nodes
        P1_down(down_node==0,:)     = 0 ; %reset probability for most DS nodes
    
        P2_up_1 = 0.25 + b2_up_1;
        P2_up_2 = 0.25 + b2_up_2;
        P2_up_1(up_nodes(:,1)==0,:) = 0 ; %reset probability for most US nodes
        P2_up_2(up_nodes(:,2)==0,:) = 0 ; %reset probability for most US nodes
        P2_down(down_node==0,:)     = 0 ; %reset probability for most DS nodes
    else
        P0_up_1 = 0.5 + b0_down/2;
        P0_up_2 = 0.5 + b0_down/2;
        P1_up_1 = 0.5 + b1_down/2;
        P1_up_2 = 0.5 + b1_down/2;
        P2_up_1 = 0.5 + b2_down/2;
        P2_up_2 = 0.5 + b2_down/2;
    end

%% Compute dispersal matrix
for i_m=1:12 %reset DP for flow regime computation
    DP0.(['M',num2str(i_m)]) = 0 * DP0.(['M',num2str(i_m)]);
    DP1.(['M',num2str(i_m)]) = 0 * DP1.(['M',num2str(i_m)]);
    DP2.(['M',num2str(i_m)]) = 0 * DP2.(['M',num2str(i_m)]);
end
for i_n = 1 : n_nodes
    % Indeces for LF and HF months
    ID_LF = find(Month_LF(i_n,:)==1);
    ID_HF = find(Month_HF(i_n,:)==1);

    % Connected nodes in LF conditions, accounting also for barriers if active
    n_DS_LF = min(degreeout(i_n),barriers(i_n)<=BarLim_LF);
    n_DS_LF = repmat(down_node(i_n),3,1) .* n_DS_LF;
    n_US_LF = barriers(up_nodes(i_n,1:degreein(i_n)))' <= BarLim_LF ;
    n_US_LF = repmat(up_nodes(i_n,1:degreein(i_n)),3,1) .* n_US_LF;

    % Connected nodes in HF conditions, accounting also for barriers if active
    n_DS_HF = min(degreeout(i_n),barriers(i_n)<=BarLim_HF);
    n_DS_HF = repmat(down_node(i_n),3,1) .* n_DS_HF;
    n_US_HF = barriers(up_nodes(i_n,1:degreein(i_n)))' <= BarLim_HF ;
    n_US_HF = repmat(up_nodes(i_n,1:degreein(i_n)),3,1) .* n_US_HF;
    
    % US probability depending on drainage area for the original model
    if ModelType == 1
        distr_LF = ones(3,2);
        distr_HF = ones(3,2);
    else
        distr_LF = n_US_LF;
        distr_HF = n_US_HF;
        for i_l = 1:numel(distr_LF)
            try distr_LF(i_l) = drainage_area(n_US_LF(i_l)); 
            catch 
                distr_LF(i_l)=0; 
            end
            try distr_HF(i_l) = drainage_area(n_US_HF(i_l)); 
            catch 
                distr_HF(i_l)=0; 
            end
        end
        distr_LF = distr_LF./sum(distr_LF,2); distr_LF(isnan(distr_LF))=0;
        distr_HF = distr_HF./sum(distr_HF,2); distr_HF(isnan(distr_HF))=0;
    end
    if isempty(distr_LF), distr_LF= zeros(3,2); end
    if isempty(distr_HF), distr_HF= zeros(3,2); end
    if isempty(n_US_LF), n_US_LF= zeros(3,2); end
    if isempty(n_US_HF), n_US_HF= zeros(3,2); end
    for i_m=ID_LF %LF conditions
        prob = [ [P0_up_1(i_n,i_m) , P0_up_2(i_n,i_m)] .* (n_US_LF(1,:)>0) .* distr_LF(1,:), P0_down(i_n,i_m)*(n_DS_LF(1)>0)  ; ...
                 [P1_up_1(i_n,i_m) , P1_up_2(i_n,i_m)] .* (n_US_LF(2,:)>0) .* distr_LF(2,:), P1_down(i_n,i_m)*(n_DS_LF(2)>0)  ; ...
                 [P2_up_1(i_n,i_m) , P2_up_2(i_n,i_m)] .* (n_US_LF(3,:)>0) .* distr_LF(3,:), P2_down(i_n,i_m)*(n_DS_LF(3)>0)] ;
        prob = prob./sum(prob,2);
        try DP0.(['M',num2str(i_m)])(i_n,[n_US_LF(1,n_US_LF(1,:)>0) n_DS_LF(1,n_DS_LF(1)>0)])   = prob(1,[n_US_LF(1,:)>0 , n_DS_LF(1)>0]); end %#ok<*TRYNC>
        try DP1.(['M',num2str(i_m)])(i_n,[n_US_LF(2,n_US_LF(2,:)>0) n_DS_LF(2,n_DS_LF(2)>0)])   = prob(2,[n_US_LF(2,:)>0 , n_DS_LF(2)>0]); end 
        try DP2.(['M',num2str(i_m)])(i_n,[n_US_LF(3,n_US_LF(3,:)>0) n_DS_LF(3,n_DS_LF(3)>0)])   = prob(3,[n_US_LF(3,:)>0 , n_DS_LF(3)>0]); end 
    end
    for i_m=ID_HF %HF conditions
        prob = [ [P0_up_1(i_n,i_m) , P0_up_2(i_n,i_m)] .* (n_US_HF(1,:)>0) .* distr_HF(1,:), P0_down(i_n,i_m)*(n_DS_HF(1)>0)  ; ...
                 [P1_up_1(i_n,i_m) , P1_up_2(i_n,i_m)] .* (n_US_HF(2,:)>0) .* distr_HF(2,:), P1_down(i_n,i_m)*(n_DS_HF(2)>0)  ; ...
                 [P2_up_1(i_n,i_m) , P2_up_2(i_n,i_m)] .* (n_US_HF(3,:)>0) .* distr_HF(3,:), P2_down(i_n,i_m)*(n_DS_HF(3)>0)] ;
        prob = prob./sum(prob,2);
        try DP0.(['M',num2str(i_m)])(i_n,[n_US_HF(1,n_US_HF(1,:)>0) n_DS_HF(1,n_DS_HF(1)>0)])   = prob(1,[n_US_HF(1,:)>0 , (n_DS_HF(1)>0)]); end
        try DP1.(['M',num2str(i_m)])(i_n,[n_US_HF(2,n_US_HF(2,:)>0) n_DS_HF(2,n_DS_HF(2)>0)])   = prob(2,[n_US_HF(2,:)>0 , n_DS_HF(2)>0]); end
        try DP2.(['M',num2str(i_m)])(i_n,[n_US_HF(3,n_US_HF(3,:)>0) n_DS_HF(3,n_DS_HF(3)>0)])   = prob(3,[n_US_HF(3,:)>0 , n_DS_HF(3)>0]); end
    end
end
