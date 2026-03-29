clc
clear
[COVID_cases,COVID_idx]=xlsread('Germany_COVID-19.xlsx');
% 把日期转换成 2020/01/27 标准格式
datesNew = cellfun(@(x) datestr(x, 'yyyy/mm/dd'), {COVID_idx{1,3:end}}, 'UniformOutput', false);
% 获取子向量
sub = COVID_cases(1,800:end);
sub(sub == 0) = NaN;
sub(sub == 1) = NaN;
COVID_cases(1,800:end) = sub;
New_Cases=COVID_cases(1,800:end);
%New_Cases_fit = smoothdata(New_Cases, 'movmean', 7);
nan_idx = find(isnan(New_Cases));
%New_Cases_fit(nan_idx)=NaN;

n=length(New_Cases);
time=[1:1:n];%月数
dt=0.001;
t=1:dt:n;

NN=100;
for i=1:length(New_Cases)
    New_Cases_G(:,i)=random('Poisson',New_Cases(i),1,NN);
end

for j=1:NN
    [beta,new_cases_P] = Beta_Inverse(time,dt,New_Cases_G(j,:),n,nan_idx);
    New_beta(j,:)=beta;
    Cases_P(j,:)=new_cases_P;
end

[fy1,fx1,Mean1]= modelCI(time,Cases_P');%new cases(Mean and confidence interval)
[fy2,fx2,Mean2]= modelCI(time,New_Cases_G');%new cases(Mean and confidence interval)
[fy_beta1,fx_beta1,Mean_beta1]= modelCI(time,New_beta');%transmission rate(Mean and confidence interval)


%% 计算MAE
[New_Cases_full, ~] = B_spline_der(time,New_Cases,1);
MAE_Mean=sum(abs(Mean1-New_Cases_full))/length(New_Cases_full)


save data;

fig = figure(1);
%[ha, pos] = tight_subplot(行数, 列数, [上下间距 左右间距],[下边距 上边距 ], [左边距 右边距 ])
[ha, pos] = tight_subplot(1,2,[.09 .14],[.195 .055],[.08 .01]);
left_color = [1 0 0];
right_color = [0 0 1];
set(fig,'defaultAxesColorOrder',[left_color; right_color]);
axes(ha(1));
yyaxis left;
idx_ok = ~isnan(fy2);
H_F1 = fill(fx2(idx_ok), sqrt(fy2(idx_ok)), [1 0.6 0.8]);
set(H_F1, 'LineStyle', 'none');
hold on
plot(time,sqrt(Mean2),'r-','LineWidth',1.2);
ylabel('$\sqrt{\mathbf{{\rm New\;cases}}}$','Interpreter','latex','Color',[1 0 0],'fontsize',18)
set(gca,'xtick',[1:20:339]);
set(gca,'xticklabel',{datesNew{800:20:end}});
ylim([0 700])
xtb = get(gca,'XTickLabel');% 获取横坐标轴标签句柄
xt = get(gca,'XTick');% 获取横坐标轴刻度句柄
yt = get(gca,'YTick'); % 获取纵坐标轴刻度句柄         
xtextp=xt;%每个标签放置位置的横坐标，这个自然应该和原来的一样了。                    
ytextp=-0.02*yt(2)*ones(1,length(xt));
text(xtextp,ytextp,xtb,'HorizontalAlignment','right','rotation',90,'fontsize',12);
set(gca,'xticklabel','');% 将原有的标签隐去
xlim([0.5 length(time)+0.5])
ax=gca;
% 设置坐标轴边框
ax.Box = 'on';
ax.LineWidth = 2;              % 较粗的边框
ax.YColor = 'r';
yyaxis right;
H_F2=fill(fx_beta1,fy_beta1,[0.57 0.82 0.99]);
set(H_F2,{'LineStyle'},{'none'});
hold on
plot(t(1:1/dt:length(t)),Mean_beta1,'b','LineWidth',1.2)
ylabel('Transmission rate (\beta(t))','Color',[0 0 1])
xlim([0.5 length(time)+0.5])
ylim([0 2])
ax = gca;
ax.YColor = 'b';
h=legend('95% CI','New cases','95% CI','Transmission rate');
set(h,'box','off');
title('(A)')
set(gca,'FontSize',15)
alpha(0.3);

axes(ha(2));
plot(time,sqrt(New_Cases),'o','Color',[0.067 0.66 0.3],'LineWidth',1)
hold on
H_F3=fill(fx1,sqrt(fy1),[1 0.075 0.65]);
set(H_F3,{'LineStyle'},{'none'});
hold on
plot(t(1:1/dt:length(t)),sqrt(Mean1),'Color',[1 0.075 0.65],'LineWidth',1.2)
ylabel('$\sqrt{\mathbf{{\rm New\;cases}}}$','Interpreter','latex','fontsize',18)
xlim([0.5 length(time)+0.5])
ylim([0 700])
set(gca,'xtick',[1:20:339]);
set(gca,'xticklabel',{datesNew{800:20:end}});
%axis([0 181 0 350]);
xtb = get(gca,'XTickLabel');% 获取横坐标轴标签句柄
xt = get(gca,'XTick');% 获取横坐标轴刻度句柄
yt = get(gca,'YTick'); % 获取纵坐标轴刻度句柄         
xtextp=xt;%每个标签放置位置的横坐标，这个自然应该和原来的一样了。                    
ytextp=-0.02*yt(2)*ones(1,length(xt));
text(xtextp,ytextp,xtb,'HorizontalAlignment','right','rotation',90,'fontsize',12);
set(gca,'xticklabel','');% 将原有的标签隐去
ax=gca;
% 设置坐标轴边框
ax.Box = 'on';
ax.LineWidth = 2;              % 较粗的边框
xlim([0.5 length(time)+0.5])
h=legend('Actual new cases','95% CI','Estimated new cases');
set(h,'box','off');
alpha(0.3);
set(gca,'FontSize',15)
title('(B)')

%print(['fig10SI','.eps'],'-depsc','-r600');






