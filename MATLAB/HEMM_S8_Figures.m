if Flag_plot
    F1=figure('color','w'); set(F1,'WindowState','maximized'); pause(0.1)
        if exist('AD_full','var')
            gplot(AD_full,[X_full Y_full],'-b');
        else
            gplot(AD,[X Y],'-b');
        end
        set(allchild(gca),'LineWidth',1.5,'HandleVisibility','off');
        hold on
        Fsize=24;
    if Plot_network_CC
        if length(CC)~=size(AD,1) %add NaN value for DS node - only graphical purposes
            VAR = log10([NaN ; CC]);
            barriers = [NaN ; barriers];
            VARname = '$\log_{10} [CC]$';
            VARlim = [1.5 4.5];
        else
            VAR = log10(CC);
            VARname = '$\log_{10} [CC]$';
            VARlim = [1.5 4.5];
        end
    if Plot_network_HSI==1 && ModelType==1
        VAR = [NaN ; mean(HSI_adu,2)];
        VARname = 'HSI';
        VARlim = [round(min(VAR,[],'all')-0.05,1) round(max(VAR,[],'all')+0.05,1)];
    end
        scatter(X,Y,250,VAR,'filled','HandleVisibility','off')
        axis equal;
        xticks('');
        yticks('');
        % title('Carrying Capacity')
        colormap turbo
        colorbar('TickLabelInterpreter','latex','FontSize',Fsize,'Limits',VARlim)
        set(F1.Children(1).Label,String = VARname,Interpreter='latex',FontSize=20);
        set(gca,'TickLabelInterpreter','latex','FontSize',Fsize)
        if Plot_gauge
            Gauge = readmatrix(['Data/',FileQ],'Sheet',2);
            plot(Gauge(1),Gauge(2),'pk','MarkerSize',24,'MarkerFaceColor',[0.30 0.75 0.93],'DisplayName','Gauge station');
            pause(0.1);
            legend('Interpreter','latex','FontSize',Fsize,'Position',[0.669791666666667 0.784186046511629 0.110173725592382 0.120015503521109]);
            pause(0.1);
        end
        if Plot_seed && length(seed)<n_nodes
            plot(X(seed+1),Y(seed+1),'s','MarkerSize',20,'LineWidth',4,'Color',[0.06 0.84 0.11],'DisplayName','Initial fish');
            pause(0.1);
            legend('Interpreter','latex','FontSize',Fsize,'Position',[0.669791666666667 0.784186046511629 0.110173725592382 0.120015503521109]);
            pause(0.1);
        elseif Plot_seed
            plot(NaN,NaN,'s','MarkerSize',24,'LineWidth',4,'Color',[0.06 0.84 0.11],'DisplayName','All nodes as IC');
            pause(0.1);
            legend('Interpreter','latex','FontSize',Fsize,'Position',[0.669791666666667 0.784186046511629 0.110173725592382 0.120015503521109]);
            pause(0.1);
        end
        if Plot_barriers && exist('Activation_barriers','var') && Activation_barriers
            plot(X(barriers==1),Y(barriers==1),'v','MarkerSize',18,'LineWidth',2,'Color',[0.93 0.63 0.19],'HandleVisibility','off');
            plot(X(barriers==2),Y(barriers==2),'^','MarkerSize',18,'LineWidth',2,'Color',[1 0.41 0.16]   ,'HandleVisibility','off');
            plot(X(barriers==3),Y(barriers==3),'d','MarkerSize',18,'LineWidth',2,'Color',[0.53 0.08 0.89],'HandleVisibility','off');
            % for legend purpose
                axes(F1,'Position',[0.05 0.05 0.01 0.01]); hold on; grid off; box off; axis off
                plot(NaN,NaN,'v','MarkerSize',18,'LineWidth',2,'Color',[0.93 0.63 0.19],'DisplayName','Type 1');
                plot(NaN,NaN,'^','MarkerSize',18,'LineWidth',2,'Color',[1 0.41 0.16]   ,'DisplayName','Type 2');
                plot(NaN,NaN,'d','MarkerSize',18,'LineWidth',2,'Color',[0.53 0.08 0.89],'DisplayName','Type 3');
                legend('Interpreter','latex','FontSize',Fsize);
                title(F1.Children(1),'Barriers'); pause(0.1)
                set(F1.Children(1),'Position',[0.699479166666666 0.573953488372093 0.0808449389068052 0.182015503875979]);
        end

        %add node ID
        if Plot_NodeID == 1 && Plot_NodeID_vec == 1
            text(F1.Children(end),X(NodeID_vec+1)+60,Y(NodeID_vec+1)+120, num2cell(NodeID_vec),'FontSize',Fsize,'Interpreter','latex');
        elseif Plot_NodeID == 1 && length(CC)~=size(AD,1)
            text(F1.Children(end),X(2:end)+60,Y(2:end)+100,num2cell(1:n_nodes),'FontSize',Fsize,'Interpreter','latex');
        elseif Plot_NodeID == 1
            text(F1.Children(end),X+60,Y+100,num2cell(1:n_nodes),'FontSize',Fsize,'Interpreter','latex');
        end
        
        %export network figure
        if ExportFig == 1 && length(seed)<=2 && Plot_network_HSI==1
                exportgraphics(gcf,['Figures/Network_Node0=',num2str(seed),'_DensityHSI.png']);
        elseif ExportFig == 1 && length(seed)<=2
                exportgraphics(gcf,['Figures/Network_Node0=',num2str(seed),'_DensityCC.png']);
        elseif ExportFig == 1 && Plot_network_HSI==1
            exportgraphics(gcf,'Figures/Network_Node0=many_DensityHSI.png');
        elseif ExportFig == 1
            exportgraphics(gcf,'Figures/Network_Node0=many_DensityCC.png');
        end
    end

    if Plot_FlowRegime
        if ~exist('Qavg_plot','var')
            Qavg_plot=Qavg; 
        end
        F2=figure('color','w'); set(F2,'WindowState','maximized'); pause(0.1)
        axes; box on; hold on
        set(F2.Children,'TickLabelInterpreter','latex','FontSize',18)
        if exist('Kfr','var')
            Marks={'o','o','o','s','^'};
            for i_Kfr = 1:length(Kfr)
                if Kfr(i_Kfr) == 0
                    plot(Qavg_plot(outlet,:,i_Kfr),'-','LineWidth',4,'Color',[0.06 0.84 0.11],'DisplayName','Natural flow regime');
                elseif Kfr(i_Kfr) == -1
                    plot(Qavg_plot(outlet,:,i_Kfr),'--','LineWidth',2,'Color',[0.85 0.33 0.10],'DisplayName','Minimum flow regime');
                else
                    plot(Qavg_plot(outlet,:,i_Kfr),'-','LineWidth',2,'Color',[0.00 0.45 0.74],'Marker',Marks{i_Kfr},'Markersize',10,'DisplayName',['$Q_{HF}$ = ',sprintf('%2.1f',Kfr(i_Kfr)),' $Q_{240}$']);
                end
            end
        else
            plot(Qavg(outlet,:),'-','LineWidth',4,'Color',[0.06 0.84 0.11],'DisplayName','Natural flow regime');
            plot(full(Month_HF(outlet,:)*mean(Qavg(outlet,Month_HF(outlet,:)==1)) + Month_LF(outlet,:)*mean(Qavg(outlet,Month_LF(outlet,:)==1)) ), ...
                    '-','LineWidth',4,'Color',[0.85 0.33 0.10],'DisplayName','LF-HF flow regime');
        end
        xlabel('Time [month]','Interpreter','latex');
        ylabel('Flow discharge [m$^3$ s$^{-1}$]','Interpreter','latex');
        legend('Interpreter','latex','FontSize',18,'Location','North'); pause(0.1)
        set(F2.Children(1),'Position',F2.Children(1).Position+[0 -0.15 0.05 0.15]);
        if ExportFig == 1
            exportgraphics(F2,'Figures/FlowRegime.png');
        end
    end
end


    
