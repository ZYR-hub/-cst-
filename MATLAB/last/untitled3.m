%% 最终优化天线回波损耗绘图 —— 可拖动信息栏（修复拖动无效问题）
clear; clc; close all;

%% ================= 用户设置 =================
data_file = 's11_final.txt';            % 数据文件（请放在当前目录）
target_bands = [1.71 1.88;              % GSM 1800
                2.40 2.484;             % WLAN 2.4
                3.40 3.69];             % WiMAX 3.5
band_names  = {'GSM 1800', 'WLAN 2.4', 'WiMAX 3.5'};
band_colors = [0.6 0.8 0.6;            % 浅绿
               0.6 0.7 1.0;            % 浅蓝
               1.0 0.9 0.5];           % 浅黄
plot_xlim = [0.5 4.0];                  % 频率范围 (GHz)
plot_ylim = [-40 5];                    % S11 显示范围 (dB)

line_width = 1.5;
font_size  = 12;
% ===========================================

%% 读取数据
fid = fopen(data_file, 'r');
if fid == -1
    error('无法打开文件 %s，请确认文件存在。', data_file);
end

data = [];
while ~feof(fid)
    line = fgetl(fid);
    if isempty(strtrim(line)), continue; end
    firstChar = strtrim(line(1));
    if ismember(firstChar, {'0','1','2','3','4','5','6','7','8','9','-','.'})
        nums = sscanf(line, '%f');
        if length(nums) >= 3
            data = [data; nums(1:3)']; % 频率, 实部, 虚部
        end
    end
end
fclose(fid);

if isempty(data)
    error('文件中无有效数据。');
end

freq = data(:,1);           % GHz
s11_real = data(:,2);
s11_imag = data(:,3);
S11_dB = 20 * log10(sqrt(s11_real.^2 + s11_imag.^2));

%% 绘图主体
fig = figure('Color', 'white', 'Position', [100 100 860 520]);
ax = axes('Parent', fig);
hold(ax, 'on');

% ---- 1. 绘制频段背景色带 ----
yl = plot_ylim;
for b = 1:size(target_bands, 1)
    x_rect = [target_bands(b,1) target_bands(b,2) target_bands(b,2) target_bands(b,1)];
    y_rect = [yl(1) yl(1) yl(2) yl(2)];
    fill(ax, x_rect, y_rect, band_colors(b,:), 'EdgeColor', 'none', ...
         'FaceAlpha', 0.25, 'HandleVisibility', 'off');
    % 频段名称写在底部
    text(ax, mean(target_bands(b,:)), yl(1)+1.5, band_names{b}, ...
         'HorizontalAlignment', 'center', 'FontSize', font_size-1, ...
         'FontWeight', 'bold', 'Color', [0.2 0.2 0.2], ...
         'BackgroundColor', 'none');
end

% ---- 2. 绘制 S11 曲线和 -10 dB 参考线 ----
plot(ax, freq, S11_dB, 'b-', 'LineWidth', line_width, 'DisplayName', 'S_{11}');
yline(ax, -10, 'r--', 'LineWidth', 1.2, 'DisplayName', '-10 dB');

% ---- 3. 计算各频段最宽 -10 dB 连续区间 ----
info_str = {};

% 插值提高带宽判断精度
freq_interp = linspace(plot_xlim(1), plot_xlim(2), 10000);
S11_interp = interp1(freq, S11_dB, freq_interp, 'linear');

for b = 1:size(target_bands, 1)
    f_low = target_bands(b,1);
    f_high = target_bands(b,2);
    
    % 取出频段内的插值数据
    idx = (freq_interp >= f_low) & (freq_interp <= f_high);
    f_seg = freq_interp(idx);
    s_seg = S11_interp(idx);
    
    below = s_seg < -10;
    if ~any(below)
        info_str{end+1} = sprintf('%s:  无 -10 dB 匹配', band_names{b});
        continue;
    end
    
    % 找出所有连续低于 -10 dB 的区间
    d = diff([0; below(:); 0]);
    starts = find(d == 1);
    ends   = find(d == -1) - 1;
    
    % 选择持续时间最长的区间
    max_len = 0;
    best_start = 0;
    best_end = 0;
    for k = 1:length(starts)
        len = ends(k) - starts(k);
        if len > max_len
            max_len = len;
            best_start = starts(k);
            best_end = ends(k);
        end
    end
    
    f_start = f_seg(best_start);
    f_end   = f_seg(best_end);
    bw_MHz  = (f_end - f_start) * 1000;
    
    info_str{end+1} = sprintf('%s:  %.3f – %.3f GHz   (BW = %.0f MHz)', ...
                              band_names{b}, f_start, f_end, bw_MHz);
    
    % 在曲线上标记起止点（红点，无文字标注）
    S_start = interp1(freq, S11_dB, f_start, 'linear');
    S_end   = interp1(freq, S11_dB, f_end,   'linear');
    plot(ax, f_start, S_start, 'ro', 'MarkerSize', 6, 'MarkerFaceColor', 'r', 'HandleVisibility', 'off');
    plot(ax, f_end,   S_end,   'ro', 'MarkerSize', 6, 'MarkerFaceColor', 'r', 'HandleVisibility', 'off');
    % 短虚线引线至 -10 dB 线
    plot(ax, [f_start f_start], [S_start -10], 'r:', 'LineWidth', 0.8, 'HandleVisibility', 'off');
    plot(ax, [f_end   f_end],   [S_end   -10], 'r:', 'LineWidth', 0.8, 'HandleVisibility', 'off');
end

% ---- 4. 创建可拖动的信息文本框 ----
if ~isempty(info_str)
    % 将字符串拼接起来
    full_str = '';
    for i = 1:numel(info_str)
        full_str = [full_str, info_str{i}, newline];
    end
    full_str(end) = [];  % 去除最后的换行

    % 初始位置：放在坐标轴内右上角（数据坐标）
    x_text = plot_xlim(2) - 0.5;
    y_text = plot_ylim(2) - 2;

    hText = text(ax, x_text, y_text, full_str, ...
                 'FontSize', font_size-1, ...
                 'BackgroundColor', 'w', ...
                 'EdgeColor', 'k', ...
                 'LineWidth', 1, ...
                 'VerticalAlignment', 'top', ...
                 'HorizontalAlignment', 'right', ...
                 'Interpreter', 'none', ...
                 'PickableParts', 'all', ...
                 'ButtonDownFcn', @startDragText);
    % 存储拖动限制及自身句柄（用于回调）
    hText.UserData = struct('xlim', plot_xlim, 'ylim', plot_ylim);
end

% ---- 5. 图形修整 ----
xlim(ax, plot_xlim);
ylim(ax, plot_ylim);
xlabel(ax, 'Frequency (GHz)', 'FontSize', font_size);
ylabel(ax, '|S_{11}| (dB)', 'FontSize', font_size);
title(ax, 'Final Optimized Antenna S_{11}', 'FontSize', font_size+2);
grid(ax, 'on');
set(ax, 'GridLineStyle', ':', 'GridAlpha', 0.6, 'FontSize', font_size-1);
legend(ax, 'Location', 'southeast', 'FontSize', font_size-2);
hold(ax, 'off');

% 保存图片
saveas(fig, 'Final_S11_with_bandwidth.png');
fprintf('图片已保存为 Final_S11_with_bandwidth.png\n');
fprintf('在图形窗口中，用鼠标直接拖动白色信息框即可调整位置。\n');

%% ==================== 局部函数定义（必须放在文件末尾） ====================
function startDragText(src, ~)
    % 鼠标按下：记录文本句柄并启动拖动
    fig = ancestor(src, 'figure');
    % 将文本句柄暂存到图形的 UserData 中
    fig.UserData = src;
    set(fig, 'WindowButtonMotionFcn', @moveText, ...
             'WindowButtonUpFcn', @stopDragText);
end

function moveText(~, ~)
    % 鼠标移动：更新文本位置
    fig = gcf;
    % 检测文本句柄是否存在
    if isempty(fig.UserData) || ~isvalid(fig.UserData) || ~isgraphics(fig.UserData)
        return;
    end
    hText = fig.UserData;
    lim = hText.UserData;  % 读取限制
    ax = gca;
    cp = ax.CurrentPoint;
    x_new = cp(1,1);
    y_new = cp(1,2);
    % 限制在坐标范围内
    if x_new < lim.xlim(1) || x_new > lim.xlim(2) || ...
       y_new < lim.ylim(1) || y_new > lim.ylim(2)
        return;
    end
    hText.Position = [x_new, y_new, 0];
end

function stopDragText(fig, ~)
    % 鼠标释放：停止拖动，清除临时数据
    set(fig, 'WindowButtonMotionFcn', '', ...
             'WindowButtonUpFcn', '');
    fig.UserData = [];  % 清除暂存的句柄
end