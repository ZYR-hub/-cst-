%% 批量处理 CST S11 数据：计算 WLAN 2.4GHz 频段 -10dB 相对带宽（Lp 参数优化）
% 功能：
%   1. 读取多个 CST 导出的 S11 数据文件
%   2. 计算每个尺寸在 WLAN 频段（2.40-2.484 GHz）内的 -10dB 相对带宽
%   3. 按相对带宽大小自动推荐最佳 Lp 尺寸
%   4. 绘制叠加对比图和子图对比图，标注三个频段

clear; clc; close all;

%% ==================== 用户设置 ====================
data_dir = pwd;
file_pattern = 's11_Lp_*.txt';
output_fig_overlay = 'S11_overlay_Lp_RBW.png';
output_fig_subplot = 'S11_subplots_Lp_RBW.png';

target_bands = [1.71 1.88; 2.40 2.484; 3.40 3.69];
band_names = {'GSM 1800', 'WLAN 2.4', 'WiMAX 3.5'};

% 优化频段范围（WLAN）
f_low  = 2.40;
f_high = 2.484;

plot_xlim = [0.5, 4.5];
plot_ylim = [-40, 0];
% ===================================================

file_list = dir(fullfile(data_dir, file_pattern));
if isempty(file_list)
    error('未找到匹配 "%s" 的文件。', file_pattern);
end
fprintf('找到 %d 个文件：\n', length(file_list));
for i = 1:length(file_list); fprintf('  %s\n', file_list(i).name); end

colors = [0,0.4470,0.7410; 0.8500,0.3250,0.0980; 0.9290,0.6940,0.1250;
          0.4940,0.1840,0.5560; 0.4660,0.6740,0.1880; 0.3010,0.7450,0.9330;
          0.6350,0.0780,0.1840];
line_width = 1.5;
font_axis = 12; font_legend = 10; font_title = 14;

results = struct('filename', {}, 'param_value', {}, 'freq', {}, 'S11_dB', {}, ...
                 'bw_abs_MHz', {}, 'f_center_GHz', {}, 'bw_rel_percent', {});

% 叠加图背景
fig_overlay = figure('Color','white','Units','centimeters','Position',[5 5 20 14]);
hold on;
ylims = plot_ylim;
for i = 1:size(target_bands,1)
    x_rect = [target_bands(i,1), target_bands(i,2), target_bands(i,2), target_bands(i,1)];
    y_rect = [ylims(1), ylims(1), ylims(2), ylims(2)];
    h_fill = fill(x_rect, y_rect, [0.85 0.85 0.85], 'EdgeColor', 'none');
    set(h_fill, 'HandleVisibility', 'off');
    text(target_bands(i,1)+0.02, ylims(1)+1.5, band_names{i}, ...
         'FontSize',9, 'VerticalAlignment','bottom');
end

for k = 1:length(file_list)
    filename = fullfile(data_dir, file_list(k).name);
    fprintf('\n处理中：%s\n', file_list(k).name);
    
    fid = fopen(filename, 'r');
    if fid == -1; warning('无法打开 %s', filename); continue; end
    data = [];
    while ~feof(fid)
        line = fgetl(fid);
        if isempty(strtrim(line)); continue; end
        firstChar = strtrim(line(1));
        if ismember(firstChar, {'0','1','2','3','4','5','6','7','8','9','-','.'})
            nums = sscanf(line, '%f');
            if length(nums) >= 2
                data = [data; nums(1:min(5,end))'];
            end
        end
    end
    fclose(fid);
    if isempty(data); warning('无有效数据'); continue; end
    
    if size(data,2) >= 5
        freq = data(:,1);
        s11_linear = sqrt(data(:,2).^2 + data(:,3).^2);
        S11_dB = 20*log10(s11_linear);
    elseif size(data,2) == 2
        freq = data(:,1);
        S11_dB = data(:,2);
    else
        warning('列数不支持'); continue;
    end
    
    [~, base_name, ~] = fileparts(file_list(k).name);
    tokens = regexp(base_name, '(\d+(?:\.\d+)?)', 'match');
    if isempty(tokens); error('文件名中未找到数字'); end
    param_value = str2double(tokens{end});
    
    % 计算 WLAN 频段相对带宽
    f_grid = linspace(f_low, f_high, 500);
    S11_grid = interp1(freq, S11_dB, f_grid, 'linear');
    below = (S11_grid < -10);
    if ~any(below)
        bw_abs = 0; f_center = NaN; bw_rel = 0;
    else
        diff_below = diff([0; below(:); 0]);
        start_idx = find(diff_below == 1);
        end_idx   = find(diff_below == -1) - 1;
        max_bw = 0; best_start = 1; best_end = 1;
        for m = 1:length(start_idx)
            bw_current = f_grid(end_idx(m)) - f_grid(start_idx(m));
            if bw_current > max_bw
                max_bw = bw_current;
                best_start = start_idx(m);
                best_end   = end_idx(m);
            end
        end
        f_low_best  = f_grid(best_start);
        f_high_best = f_grid(best_end);
        bw_abs = (f_high_best - f_low_best) * 1000;
        f_center = (f_low_best + f_high_best) / 2;
        bw_rel = (f_high_best - f_low_best) / f_center * 100;
    end
    
    results(k).filename = file_list(k).name;
    results(k).param_value = param_value;
    results(k).freq = freq;
    results(k).S11_dB = S11_dB;
    results(k).bw_abs_MHz = bw_abs;
    results(k).f_center_GHz = f_center;
    results(k).bw_rel_percent = bw_rel;
    
    fprintf('  WLAN频段 -10dB相对带宽: %.2f%% (绝对带宽 %.1f MHz, 中心频率 %.4f GHz)\n', ...
            bw_rel, bw_abs, f_center);
    
    plot(freq, S11_dB, 'Color', colors(mod(k-1,size(colors,1))+1,:), ...
         'LineWidth', line_width, 'DisplayName', sprintf('Lp=%.1f mm', param_value));
end

if isempty(results); error('没有成功读取任何文件。'); end
[~, sorted_idx] = sort([results.bw_rel_percent], 'descend');
best_result = results(sorted_idx(1));

fprintf('\n========== WLAN 频段相对带宽评判结果 ==========\n');
fprintf('%-10s %-18s %-18s %-18s\n', 'Lp(mm)', '绝对带宽(MHz)', '中心频率(GHz)', '相对带宽(%)');
for k = sorted_idx'
    fprintf('%-10.1f %-18.1f %-18.4f %-18.2f', ...
            results(k).param_value, results(k).bw_abs_MHz, ...
            results(k).f_center_GHz, results(k).bw_rel_percent);
    if k == sorted_idx(1); fprintf('   ★ 最佳'); end
    fprintf('\n');
end
fprintf('================================================\n\n');

yline(-10, 'r--', 'LineWidth',1.2, 'DisplayName','-10 dB参考线');
xlabel('Frequency (GHz)', 'FontSize',font_axis);
ylabel('S_{11} (dB)', 'FontSize',font_axis);
title('不同 Lp 尺寸回波损耗对比 (WLAN频段相对带宽优化)', 'FontSize',font_title);
grid on; set(gca, 'GridLineStyle',':', 'GridAlpha',0.5, 'FontSize',font_axis-1);
xlim(plot_xlim); ylim(plot_ylim);
legend('Location','best', 'FontSize',font_legend);
hold off;
print(fig_overlay, output_fig_overlay, '-dpng', '-r300');
fprintf('叠加图已保存：%s\n', output_fig_overlay);

% 子图
fig_sub = figure('Color','white','Units','centimeters','Position',[5 5 22 16]);
n_files = length(results);
rows = ceil(n_files/2);
for k = 1:n_files
    subplot(rows,2,k); hold on;
    yl = plot_ylim;
    for b = 1:size(target_bands,1)
        x_rect = [target_bands(b,1), target_bands(b,2), target_bands(b,2), target_bands(b,1)];
        y_rect = [yl(1), yl(1), yl(2), yl(2)];
        h_fill = fill(x_rect, y_rect, [0.9 0.9 0.9], 'EdgeColor','none');
        set(h_fill, 'HandleVisibility','off');
    end
    % 高亮 WLAN 频段（浅蓝色）
    x_wlan = [2.40, 2.484, 2.484, 2.40];
    y_wlan = [yl(1), yl(1), yl(2), yl(2)];
    h_wlan = fill(x_wlan, y_wlan, [0.7 0.85 1.0], 'EdgeColor','none');
    set(h_wlan, 'HandleVisibility','off');
    
    plot(results(k).freq, results(k).S11_dB, 'b-', 'LineWidth',1.5);
    yline(-10, 'r--', 'LineWidth',1);
    grid on; xlim(plot_xlim); ylim(plot_ylim);
    title(sprintf('Lp=%.1f mm, 相对带宽=%.2f%%', results(k).param_value, results(k).bw_rel_percent), 'FontSize',10);
    xlabel('Frequency (GHz)'); ylabel('S_{11} (dB)');
    if k==1; legend('S_{11}','-10dB','Location','best','FontSize',8); end
    hold off;
end
sgtitle('各 Lp 尺寸回波损耗详细对比 (蓝色内为WLAN频段)', 'FontSize',14);
print(fig_sub, output_fig_subplot, '-dpng', '-r300');
fprintf('子图已保存：%s\n', output_fig_subplot);
fprintf('\n程序运行完毕。最佳 Lp 尺寸推荐：%.1f mm (相对带宽 %.2f%%)\n', ...
        best_result.param_value, best_result.bw_rel_percent);