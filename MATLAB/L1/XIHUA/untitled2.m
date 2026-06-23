% 生成文件名序列：28.0, 28.5, 29.0, 29.5, 30.0, 30.5, 31.0
startVal = 20.3;
endVal = 20.8;
step = 0.1;

% 使用向量化避免浮点误差：例如 28:0.5:31 直接生成 
values = startVal : step : endVal;

for i = 1:length(values)
    % 保留一位小数构造文件名
    filename = sprintf('s11_L1_%.1f.txt', values(i));
    
    % 打开文件（若已存在则覆盖）
    fid = fopen(filename, 'w');
    
    % 写入内容（示例：写入参数名和值，也可留空仅创建空文件）
    fprintf(fid, 's11_L1 = %.1f\n', values(i));
    
    % 关闭文件
    fclose(fid);
end

disp('所有文件已生成。');