function [n,Flux]=FishDynamics_GC(mu,l,P,tspan,n_init,model)
% This function implement the continuous part of the model (equation 1-3)
% mu: mortality rate (vector)
% l: moevement rate (vector)
% P: Disperal matrix
% tspan: timepoints for output
% n_init: initial abundance (vector)
% type: text string to indicate the type of model
    % 'orig'  for the original equation
    % 'begin' for fish movement at the begininning of the month, before mortality
    % 'end'   for fish movement at the end of the month after mortality

    option=odeset('NonNegative',1:length(n_init));
    if strcmp(model,'orig')
            [~,n]=ode45(@eqs,tspan,n_init,option);
            Flux = P'*(l.*(n(end-1,:)'));
            n = n(end,:)';
    elseif strcmp(model,'begin')
            Flux = P'*(l.*n_init);
            n_init = (1-l).*n_init + Flux;
            [~,n]=ode45(@eqs,tspan,n_init,option);
            n = n(end,:)'; 
    elseif strcmp(model,'end')
            [~,n]=ode45(@eqs,tspan,n_init,option);
            n = n(end,:)'; 
            Flux = P'*(l.*n);
            n = (1-l).*n + Flux;
    end

    function dn=eqs(t,n)
        if strcmp(model,'orig')
            dn=P'*(l.*n)-(mu+l).*n;
        else
            dn=-mu.*n;
        end
    end
end
