%% 批量处理 CST S11 数据：仅计算 GSM 频段 -10dB 相对带宽 + 专业绘图
% 功能：
%   1. 读取多个 CST 导出的 S11 数据文件（支持 2 列或 5 列）
%   2. 计算每个尺寸在 GSM 频段内的 -10dB 相对带宽
%   3. 按相对带宽大小自动推荐最佳尺寸
%   4. 绘制叠加对比图和子图对比图，标注 GSM/WLAN/WiMAX 频段
%   5. 子图中先绘制背景填充，再绘制曲线，确保曲线不被覆盖

clear; clc; close all;

%% ==================== 用户设置 ====================
data_dir = pwd;                        % 数据文件夹路径（当前目录，可修改）
file_pattern = 's11_L1_*.txt';         % 文件匹配模式（根据实际命名修改）
output_fig_overlay = 'S11_overlay_GSM_RBW.png';   % 叠加对比图
output_fig_subplot = 'S11_subplots_GSM_RBW.png';  % 子图对比图

% 目标频段定义 [下限, 上限] (GHz)
target_bands = [1.71 1.88;   % GSM 1800（主要优化对象）
                2.40 2.484;  % WLAN 2.4（仅用于观察）
                3.40 3.69];  % WiMAX 3.5（仅用于观察）
band_names = {'GSM 1800', 'WLAN 2.4', 'WiMAX 3.5'};

% GSM 频段范围（用于相对带宽计算）
f_GSM_low  = 1.71;   % GHz
f_GSM_high = 1.88;   % GHz

% 绘图范围（频率，单位 GHz）
plot_xlim = [0.5, 4.5];
plot_ylim = [-40, 0];
% ===================================================

%% 获取文件列表
file_list = dir(fullfile(data_dir, file_pattern));
if isempty(file_list)
    error('未找到匹配 "%s" 的文件，请检查 file_pattern 和文件夹路径。', file_pattern);
end
fprintf('找到 %d 个文件：\n', length(file_list));
for i = 1:length(file_list)
    fprintf('  %s\n', file_list(i).name);
end

%% 预定义颜色和线型
colors = [0, 0.4470, 0.7410;   % 蓝
          0.8500, 0.3250, 0.0980; % 橙
          0.9290, 0.6940, 0.1250; % 黄
          0.4940, 0.1840, 0.5560; % 紫
          0.4660, 0.6740, 0.1880; % 绿
          0.3010, 0.7450, 0.9330; % 青
          0.6350, 0.0780, 0.1840];% 红
line_width = 1.5;
font_size_axis = 12;
font_size_legend = 10;
font_size_title = 14;

%% 存储各尺寸的性能数据
results = struct('filename', {}, 'param_value', {}, 'freq', {}, 'S11_dB', {}, ...
                 'bw_abs_MHz', {}, 'f_center_GHz', {}, 'bw_rel_percent', {});

%% 创建叠加对比图（先画背景，再画曲线）
fig_overlay = figure('Color', 'white', 'Units', 'centimeters', 'Position', [5 5 20 14]);
hold on;

% 先绘制目标频段背景（浅灰色）
ylimits = plot_ylim;
for i = 1:size(target_bands,1)
    x_rect = [target_bands(i,1), target_bands(i,2), target_bands(i,2), target_bands(i,1)];
    y_rect = [ylimits(1), ylimits(1), ylimits(2), ylimits(2)];
    fill(x_rect, y_rect, [0.85 0.85 0.85], 'EdgeColor', 'none');
    text(target_bands(i,1)+0.02, ylimits(1)+1.5, band_names{i}, ...
         'FontSize', 9, 'VerticalAlignment', 'bottom', 'BackgroundColor', 'none');
end

%% 循环处理每个文件
for k = 1:length(file_list)
    filename = fullfile(data_dir, file_list(k).name);
    fprintf('\n处理中：%s\n', file_list(k).name);
    
    % ---------- 读取数据 ----------
    fid = fopen(filename, 'r');
    if fid == -1
        warning('无法打开 %s，跳过。', filename);
        continue;
    end
    data = [];
    while ~feof(fid)
        line = fgetl(fid);
        if isempty(strtrim(line)), continue; end
        firstChar = strtrim(line(1));
        if ismember(firstChar, {'0','1','2','3','4','5','6','7','8','9','-','.'})
            nums = sscanf(line, '%f');
            if length(nums) >= 2
                data = [data; nums(1:min(5,end))'];
            end
        end
    end
    fclose(fid);
    if isempty(data)
        warning('文件 %s 无有效数据，跳过。', filename);
        continue;
    end
    
    % 计算 S11(dB)
    if size(data,2) >= 5
        freq = data(:,1);
        s11_linear = sqrt(data(:,2).^2 + data(:,3).^2);
        S11_dB = 20 * log10(s11_linear);
    elseif size(data,2) == 2
        freq = data(:,1);
        S11_dB = data(:,2);
    else
        warning('文件 %s 列数不支持，跳过。', filename);
        continue;
    end
    
    % ---------- 提取参数值（稳健方式）----------
    [~, base_name, ~] = fileparts(file_list(k).name);
    tokens = regexp(base_name, '(\d+(?:\.\d+)?)', 'match');
    if ~isempty(tokens)
        param_value = str2double(tokens{end});
    else
        error('文件名 %s 中未找到数字，请检查命名规则（例如 s11_L1_20.9.txt）。', file_list(k).name);
    end
    
    % ---------- 计算 GSM 频段内的 -10dB 相对带宽 ----------
    % 在 GSM 频段内进行细密插值
    f_grid = linspace(f_GSM_low, f_GSM_high, 500);
    S11_grid = interp1(freq, S11_dB, f_grid, 'linear');
    
    % 找到所有 S11 < -10 dB 的连续区间
    below = (S11_grid < -10);
    if ~any(below)
        % GSM 频段内无 -10dB 以下区间
        bw_abs_MHz   = 0;
        f_center_GHz = NaN;
        bw_rel_pct   = 0;
    else
        % 检测连续区间的边界
        diff_below = diff([0; below(:); 0]);
        start_idx = find(diff_below == 1);
        end_idx   = find(diff_below == -1) - 1;
        
        % 找出带宽最大的连续区间
        max_bw = 0;
        best_start = 1;
        best_end   = 1;
        for m = 1:length(start_idx)
            bw_current = f_grid(end_idx(m)) - f_grid(start_idx(m));
            if bw_current > max_bw
                max_bw     = bw_current;
                best_start = start_idx(m);
                best_end   = end_idx(m);
            end
        end
        
        f_low_best  = f_grid(best_start);
        f_high_best = f_grid(best_end);
        bw_abs_MHz   = (f_high_best - f_low_best) * 1000;   % 绝对带宽 (MHz)
        f_center_GHz = (f_low_best + f_high_best) / 2;      % 中心频率 (GHz)
        bw_rel_pct   = (f_high_best - f_low_best) / f_center_GHz * 100;  % 相对带宽 (%)
    end
    
    % 存储结果
    results(k).filename      = file_list(k).name;
    results(k).param_value   = param_value;
    results(k).freq          = freq;
    results(k).S11_dB        = S11_dB;
    results(k).bw_abs_MHz    = bw_abs_MHz;
    results(k).f_center_GHz  = f_center_GHz;
    results(k).bw_rel_percent = bw_rel_pct;
    
    % 绘制曲线到叠加图（背景已存在）
    plot(freq, S11_dB, 'Color', colors(mod(k-1, size(colors,1))+1, :), ...
         'LineWidth', line_width, 'DisplayName', sprintf('L1=%.1f mm', param_value));
    
    if bw_rel_pct > 0
        fprintf('  GSM频段 -10dB相对带宽: %.2f%% (绝对带宽 %.1f MHz, 中心频率 %.4f GHz)\n', ...
                bw_rel_pct, bw_abs_MHz, f_center_GHz);
    else
        fprintf('  GSM频段内无 -10dB 以下区间，相对带宽为 0。\n');
    end
end

%% 按相对带宽排序
if isempty(results)
    error('没有成功读取任何文件。');
end

[~, sorted_idx] = sort([results.bw_rel_percent], 'descend');
best_result = results(sorted_idx(1));

%% 输出评判结果
fprintf('\n========== GSM 频段相对带宽评判结果 ==========\n');
fprintf('%-10s %-18s %-18s %-18s\n', 'L1(mm)', '绝对带宽(MHz)', '中心频率(GHz)', '相对带宽(%)');
for k = sorted_idx'
    fprintf('%-10.1f %-18.1f %-18.4f %-18.2f', ...
            results(k).param_value, results(k).bw_abs_MHz, ...
            results(k).f_center_GHz, results(k).bw_rel_percent);
    if k == sorted_idx(1)
        fprintf('   ★ 最佳');
    end
    fprintf('\n');
end
fprintf('===============================================\n\n');

%% 完善叠加图（添加参考线等）
yline(-10, 'r--', 'LineWidth', 1.2, 'DisplayName', '-10 dB 参考线');
xlabel('Frequency (GHz)', 'FontSize', font_size_axis);
ylabel('S_{11} (dB)', 'FontSize', font_size_axis);
title('不同 L1 尺寸下的回波损耗对比 (GSM 频段为重点)', 'FontSize', font_size_title);
grid on;
set(gca, 'GridLineStyle', ':', 'GridAlpha', 0.5, 'FontSize', font_size_axis-1);
xlim(plot_xlim);
ylim(plot_ylim);
legend('Location', 'best', 'FontSize', font_size_legend);
hold off;
print(fig_overlay, output_fig_overlay, '-dpng', '-r300');
fprintf('叠加对比图已保存：%s\n', output_fig_overlay);

%% 创建子图对比（修正顺序：先画填充背景，再画曲线）
fig_sub = figure('Color', 'white', 'Units', 'centimeters', 'Position', [5 5 22 16]);
n_files = length(results);
rows = ceil(n_files / 2);
for k = 1:n_files
    subplot(rows, 2, k);
    hold on;
    
    % 1. 先绘制目标频段背景（浅灰色）
    yl = plot_ylim;
    for b = 1:size(target_bands,1)
        x_rect = [target_bands(b,1), target_bands(b,2), target_bands(b,2), target_bands(b,1)];
        y_rect = [yl(1), yl(1), yl(2), yl(2)];
        fill(x_rect, y_rect, [0.9 0.9 0.9], 'EdgeColor', 'none');
    end
    
    % 2. 再绘制 GSM 频段高亮条（浅绿色）
    x_gsm = [f_GSM_low, f_GSM_high, f_GSM_high, f_GSM_low];
    y_gsm = [yl(1), yl(1), yl(2), yl(2)];
    fill(x_gsm, y_gsm, [0.8 0.9 0.8], 'EdgeColor', 'none');
    
    % 3. 最后绘制 S11 曲线和 -10dB 参考线（确保在最上层）
    plot(results(k).freq, results(k).S11_dB, 'b-', 'LineWidth', 1.5);
    yline(-10, 'r--', 'LineWidth', 1);
    
    grid on;
    xlim(plot_xlim);
    ylim(plot_ylim);
    title(sprintf('L1 = %.1f mm, 相对带宽 = %.2f%%', ...
          results(k).param_value, results(k).bw_rel_percent), 'FontSize', 10);
    xlabel('Frequency (GHz)');
    ylabel('S_{11} (dB)');
    if k == 1
        legend('S_{11}', '-10 dB', 'Location', 'best', 'FontSize', 8);
    end
    hold off;
end
sgtitle('各尺寸天线回波损耗详细对比 (绿色为GSM频段)', 'FontSize', 14);
print(fig_sub, output_fig_subplot, '-dpng', '-r300');
fprintf('子图对比已保存：%s\n', output_fig_subplot);

fprintf('\n程序运行完毕。最佳 L1 尺寸推荐：%.1f mm (相对带宽 %.2f%%)\n', ...
        best_result.param_value, best_result.bw_rel_percent);