clc
clear
SF=[1,2,3,8,2,12,1,1,1];
n=length(SF);
time=[1:1:n];%月数
dt=0.01;
t=1:dt:n;
[YY] = B_spline(time,log(SF),dt);
yy=exp(YY);

[YY1] = B_spline(time,SF,dt);


fig = figure(1);
%[ha, pos] = tight_subplot(行数, 列数, [上下间距 左右间距],[下边距 上边距 ], [左边距 右边距 ])
[ha, pos] = tight_subplot(1,1,[.09 .06],[.08 .035],[.04 .04]);

axes(ha(1));
plot(time,SF,'ks','LineWidth',2)
hold on
plot(t,yy,'b-','LineWidth',2)
hold on
plot(t,YY1,'r-','LineWidth',2)
hold on
plot([0.8 length(time)+0.2],[0,0],'k-','LineWidth',2)

% 填充黑色直线（x轴）下方和红色曲线上方的区域
% 找到红色曲线在x轴下方的部分
x_fill = t;
y_curve = YY1;
y_axis = zeros(size(t)); % x轴（y=0）

% 创建填充区域：对于每个x，上边界是红色曲线和x轴中较大的值，下边界是较小的值
% 但由于您要的是x轴下方和红色曲线上方，这只有在红色曲线在x轴下方时才成立
% 所以我们需要找到红色曲线 < 0 的区域
below_zero = y_curve < 0;

if any(below_zero)
    % 提取红色曲线在x轴下方的连续区域
    regions = find_regions(below_zero);
    
    for i = 1:size(regions, 1)
        start_idx = regions(i, 1);
        end_idx = regions(i, 2);
        
        region_x = x_fill(start_idx:end_idx);
        region_curve = y_curve(start_idx:end_idx);
        region_axis = y_axis(start_idx:end_idx);
        
        % 填充区域：从红色曲线到x轴
        x_fill_region = [region_x, fliplr(region_x)];
        y_fill_region = [region_curve, fliplr(region_axis)];
        
        fill(x_fill_region, y_fill_region, 'y', 'FaceAlpha', 0.5, 'EdgeColor', 'none');
    end
end

ylabel('Assumed new cases')
xlabel('Time')
set(gca,'xtick',[1 2 3 4 5 6 7 8 9]);
set(gca,'xticklabel',{'1','2','3','4','5','6','7','8','9'});
%axis([0 181 -1 30]);
set(gca,'FontSize',15)
ax=gca;
% 设置坐标轴边框
ax.Box = 'on';
ax.LineWidth = 2;              % 较粗的边框
xlim([0.9 length(time)+0.1])
h=legend('Assumed new cases','Exponential B-spline Interpolation','B-spline Interpolation');
set(h,'box','off');

% 辅助函数：找到连续的True区域
function regions = find_regions(logical_vec)
    regions = [];
    in_region = false;
    start_idx = 1;
    
    for i = 1:length(logical_vec)
        if logical_vec(i) && ~in_region
            % 开始新区域
            in_region = true;
            start_idx = i;
        elseif ~logical_vec(i) && in_region
            % 结束当前区域
            in_region = false;
            regions = [regions; start_idx, i-1];
        end
    end
    
    % 处理最后一个区域
    if in_region
        regions = [regions; start_idx, length(logical_vec)];
    end
end

%print(['fig1','.eps'],'-depsc','-r600');