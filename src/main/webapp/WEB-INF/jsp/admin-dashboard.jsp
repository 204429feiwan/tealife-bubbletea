<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.bubbletea.entity.*, java.util.*" %>
<%
    User user = (User) session.getAttribute("user");
    String ctx = request.getContextPath();
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>数据大屏 · TeaLife 管理后台</title>
    <link rel="stylesheet" href="<%= ctx %>/css/style.css">
    <script src="https://cdn.jsdelivr.net/npm/echarts@5.5.0/dist/echarts.min.js"></script>
    <style>
        .dashboard { display:grid; grid-template-columns:1fr 1fr; gap:24px; margin-top:24px; }
        .chart-box { background:#fff; border-radius:14px; padding:24px; box-shadow:0 2px 16px rgba(0,0,0,.06); }
        .chart-box.full { grid-column:1/-1; }
        .chart-box h3 { font-size:16px; font-weight:700; margin-bottom:16px; color:var(--text); }
        .stat-row { display:grid; grid-template-columns:repeat(5,1fr); gap:16px; margin-bottom:24px; }
        .stat-item { background:#fff; border-radius:14px; padding:24px; text-align:center; box-shadow:0 2px 12px rgba(0,0,0,.05); }
        .stat-item .num { font-size:32px; font-weight:800; color:var(--green-700); }
        .stat-item .label { font-size:13px; color:var(--text-muted); margin-top:4px; }
    </style>
</head>
<body>
<nav class="navbar">
    <a href="<%= ctx %>/home" class="brand"><span class="icon">🍵</span> TeaLife</a>
    <div class="nav-links">
        <a href="<%= ctx %>/admin/home">管理首页</a>
        <a href="<%= ctx %>/admin/dashboard" class="active">📊 数据大屏</a>
        <a href="<%= ctx %>/admin/drink">饮品管理</a>
        <a href="<%= ctx %>/admin/brand">品牌管理</a>
        <a href="<%= ctx %>/admin/order">订单管理</a>
        <a href="<%= ctx %>/admin/user">用户管理</a>
    </div>
    <div class="nav-right">
        <span class="user">👤 <%= user != null ? user.getUsername() : "" %></span>
        <a href="<%= ctx %>/user/logout" class="btn-sm btn-outline">退出</a>
    </div>
</nav>

<div class="container" style="padding-top:24px;">
    <h2 style="font-size:24px;margin-bottom:8px;">📊 数据可视化大屏</h2>
    <p style="color:var(--text-muted);font-size:14px;">实时监控平台运营数据</p>

    <!-- 统计卡片 -->
    <div class="stat-row" id="statCards" style="margin-top:20px;">
        <div class="stat-item"><div class="num" id="todaySales">--</div><div class="label">今日销售额 (元)</div></div>
        <div class="stat-item"><div class="num" id="weekSales">--</div><div class="label">本周销售额 (元)</div></div>
        <div class="stat-item"><div class="num" id="orderCount">--</div><div class="label">总订单数</div></div>
        <div class="stat-item"><div class="num" id="userCount">--</div><div class="label">总用户数</div></div>
        <div class="stat-item"><div class="num" id="drinkCount">--</div><div class="label">在售饮品</div></div>
    </div>

    <div class="dashboard">
        <!-- 近7天销售趋势 -->
        <div class="chart-box">
            <h3>📈 近7天销售趋势</h3>
            <div id="chartSalesTrend" style="height:320px;"></div>
        </div>

        <!-- 品类销售占比 -->
        <div class="chart-box">
            <h3>🍩 品类销售占比</h3>
            <div id="chartCategory" style="height:320px;"></div>
        </div>

        <!-- 品牌销售对比 -->
        <div class="chart-box">
            <h3>🏷️ 品牌销售额对比</h3>
            <div id="chartBrand" style="height:320px;"></div>
        </div>

        <!-- 热销TOP10 -->
        <div class="chart-box">
            <h3>🔥 热销 TOP10</h3>
            <div id="chartTop10" style="height:320px;"></div>
        </div>

        <!-- 用户口味分布 -->
        <div class="chart-box">
            <h3>👅 用户口味偏好分布</h3>
            <div id="chartTaste" style="height:320px;"></div>
        </div>

        <!-- 时段销售热力 -->
        <div class="chart-box">
            <h3>⏰ 时段销售热力图</h3>
            <div id="chartHeatmap" style="height:320px;"></div>
        </div>
    </div>
</div>

<script>
var ctx = '<%= ctx %>';
var colors = ['#5b8c5a','#7cb342','#4a6741','#8bc34a','#a5d6a7','#c8e6c9','#d4843a','#f0a050','#e8c97a','#c5b8a8'];

// 获取数据
fetch(ctx + '/admin/stats/overview').then(r=>r.json()).then(d=>{
    document.getElementById('todaySales').textContent = d.todaySales || 0;
    document.getElementById('weekSales').textContent = d.weekSales || 0;
    document.getElementById('orderCount').textContent = d.orderCount || 0;
    document.getElementById('userCount').textContent = d.userCount || 0;
    document.getElementById('drinkCount').textContent = d.drinkCount || 0;
});

// 销售趋势折线图
fetch(ctx+'/admin/stats/salesTrend').then(r=>r.json()).then(data=>{
    var chart = echarts.init(document.getElementById('chartSalesTrend'));
    chart.setOption({
        tooltip:{trigger:'axis'},
        xAxis:{type:'category',data:data.map(d=>d.date),axisLabel:{rotate:30}},
        yAxis:{type:'value',name:'元'},
        series:[{data:data.map(d=>d.total),type:'line',smooth:true,
            areaStyle:{color:'rgba(91,140,90,.15)'},
            lineStyle:{color:'#5b8c5a',width:3},
            itemStyle:{color:'#5b8c5a'}}],
        grid:{left:'10%',right:'5%',bottom:'20%'}
    });
});

// 品类环形图
fetch(ctx+'/admin/stats/category').then(r=>r.json()).then(data=>{
    var chart = echarts.init(document.getElementById('chartCategory'));
    chart.setOption({
        tooltip:{trigger:'item'},
        series:[{type:'pie',radius:['45%','72%'],data:data,
            label:{formatter:'{b}\n{d}%'},
            itemStyle:{borderRadius:6,borderColor:'#fff',borderWidth:3}}],
        color:colors
    });
});

// 品牌柱状图
fetch(ctx+'/admin/stats/brand').then(r=>r.json()).then(data=>{
    var chart = echarts.init(document.getElementById('chartBrand'));
    chart.setOption({
        tooltip:{trigger:'axis'},
        xAxis:{type:'category',data:data.map(d=>d.name)},
        yAxis:{type:'value',name:'元'},
        series:[{data:data.map(d=>d.value),type:'bar',
            itemStyle:{color:new echarts.graphic.LinearGradient(0,0,0,1,[
                {offset:0,color:'#7cb342'},{offset:1,color:'#4a6741'}
            ]),borderRadius:[6,6,0,0]}}],
        grid:{left:'10%',right:'5%',bottom:'15%'}
    });
});

// 热销TOP10 横向柱状图
fetch(ctx+'/admin/stats/top10').then(r=>r.json()).then(data=>{
    var chart = echarts.init(document.getElementById('chartTop10'));
    var names = data.map(d=>d.name).reverse();
    var values = data.map(d=>d.value).reverse();
    chart.setOption({
        tooltip:{trigger:'axis'},
        xAxis:{type:'value',name:'销量'},
        yAxis:{type:'category',data:names,axisLabel:{fontSize:11}},
        series:[{data:values,type:'bar',
            itemStyle:{color:new echarts.graphic.LinearGradient(0,0,1,0,[
                {offset:0,color:'#4a6741'},{offset:1,color:'#7cb342'}
            ]),borderRadius:[0,4,4,0]}}],
        grid:{left:'25%',right:'5%'}
    });
});

// 口味分布饼图
fetch(ctx+'/admin/stats/tasteDist').then(r=>r.json()).then(data=>{
    var chart = echarts.init(document.getElementById('chartTaste'));
    chart.setOption({
        tooltip:{trigger:'item'},
        series:[{type:'pie',radius:'65%',data:data,
            label:{formatter:'{b}: {c}人'},
            itemStyle:{borderRadius:4,borderColor:'#fff',borderWidth:2}}],
        color:['#d4843a','#5b8c5a','#7cb342','#f0a050','#e8c97a','#a5d6a7']
    });
});

// 时段热力图
fetch(ctx+'/admin/stats/hourHeatmap').then(r=>r.json()).then(data=>{
    var chart = echarts.init(document.getElementById('chartHeatmap'));
    var days = ['','周日','周一','周二','周三','周四','周五','周六'];
    var hours = Array.from({length:24},(_,i)=>i+'时');
    var heatData = data.map(d=>[d.hour,d.day-1,d.value]);
    chart.setOption({
        tooltip:{formatter:function(p){return days[p.value[1]+1]+' '+p.value[0]+':00 → '+p.value[2]+'单';}},
        xAxis:{type:'category',data:hours,axisLabel:{fontSize:10},splitArea:{show:true}},
        yAxis:{type:'category',data:days.slice(1),axisLabel:{fontSize:11}},
        visualMap:{min:0,max:Math.max(...data.map(d=>d.value),1),calculable:true,
            orient:'horizontal',left:'center',bottom:'5%',
            inRange:{color:['#e8f5e9','#c8e6c9','#a5d6a7','#7cb342','#4a6741','#2e3d2e']}},
        series:[{type:'heatmap',data:heatData,
            label:{show:false},emphasis:{itemStyle:{shadowBlur:10,shadowColor:'rgba(0,0,0,.3)'}}}],
        grid:{left:'8%',right:'5%',bottom:'18%',top:'5%'}
    });
});
</script>
</body>
</html>
