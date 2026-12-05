#!/system/bin/sh
# 斐讯 T1 影院级 10-bit + BT.2390 极致画质注入脚本

# 1. 临时放行权限
setenforce 0 2>/dev/null

# 2. 激活 4K 60Hz 10-bit 色深通道 (仅在未处于 cd=5 时触发重协商，避免重复闪屏)
echo 420,10bit > /sys/class/amhdmitx/amhdmitx0/attr
if ! cat /sys/class/amhdmitx/amhdmitx0/config | grep -q "cd = 5"; then
    echo 31183118 | su 1000 sh -c 'echo 2160p60hz420 > /sys/class/display/mode' 2>/dev/null
    sleep 1
fi

# 3. 注入 HDR -> SDR 映射开关与 Ultra Punch 35 点曲线
echo 1 > /sys/module/am_vecm/parameters/hdr_mode
echo 0,16,46,76,107,137,168,198,228,306,388,444,489,529,565,599,630,660,688,714,740,765,789,812,834,856,877,898,919,938,958,977,996,1014,1023 > /sys/module/am_vecm/parameters/knee_setting
echo 1 > /sys/module/am_vecm/parameters/knee_interpolation_mode
echo 0 > /sys/module/am_vecm/parameters/knee_factor
echo 0 > /sys/module/am_vecm/parameters/range_control
echo 0 > /sys/module/am_vecm/parameters/hdr_flag
echo 0 > /sys/module/am_vecm/parameters/sdr_saturation_offset
echo 0,0 > /sys/module/am_vecm/parameters/extra_sat_lut

# 4. 硬件直方图与白场/黑场拉伸 (默认关闭 DNLP 与拉伸，避免低亮人脸过饱和)
echo 3 > /sys/module/am_vecm/parameters/ve_dnlp_method
echo 1 > /sys/module/am_vecm/parameters/dnlp_respond
echo 0x0 > /sys/class/amvecm/dnlp
echo 0 > /sys/module/am_vecm/parameters/dnlp_en
echo 0 > /sys/module/am_vecm/parameters/dnlp_en_2
echo 8 > /sys/module/am_vecm/parameters/dnlp_adj_level
echo 8 > /sys/module/am_vecm/parameters/ve_dnlp_adj_level
echo 255 > /sys/module/am_vecm/parameters/ve_dnlp_strength
echo 0 > /sys/module/am_vecm/parameters/ve_dnlp_whtext
echo 0 > /sys/module/am_vecm/parameters/ve_dnlp_set_wext
echo 0 > /sys/module/am_vecm/parameters/ve_dnlp_blkext
echo 0 > /sys/module/am_vecm/parameters/ve_dnlp_set_bext

# 5. 线性曝光 1.50x + 75% 均衡色域矩阵系数 (VPP_LUT_OETF=8, VPP_MATRIX_EOTF=16)
echo "2384,-764,-84,-160,1705,-10,-29,-146,1710,0" > /sys/module/am_vecm/parameters/video_eotf_coeff
echo 8 > /sys/module/am_vecm/parameters/reload_lut
echo 16 > /sys/module/am_vecm/parameters/reload_mtx

# 6. 视频对比度默认 0 (避免 YUV 对比度压暗低亮人脸并拉高饱和度)
echo 0 > /sys/class/video/contrast
