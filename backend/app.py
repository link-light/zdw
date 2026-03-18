import os
from datetime import datetime, timedelta

from flask import Flask, jsonify, request, send_from_directory
from flask_cors import CORS


def create_app():
    app = Flask(__name__)
    # 允许所有来源访问API
    CORS(app, resources={
        r"/api/*": {
            "origins": ["*", "http://localhost:8080", "http://localhost:8081"],
            "methods": ["GET", "POST", "PUT", "DELETE", "OPTIONS"],
            "allow_headers": ["*"]
        }
    })

    frontend_dir = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "frontend"))

    # 模拟数据存储
    sensors_data = [
        {
            "sensorId": "S001",
            "sensorName": "井点1",
            "latitude": 31.2304,
            "longitude": 121.4737,
            "installLocation": "黄浦区南京东路",
            "monitoringRange": "500m半径",
            "drainageArea": 15000,
            "pipelineLength": 6000,
            "sensorType": "level_flow",
            "status": "normal",
        },
        {
            "sensorId": "S002",
            "sensorName": "井点2",
            "latitude": 31.235,
            "longitude": 121.48,
            "installLocation": "静安区静安寺",
            "monitoringRange": "400m半径",
            "drainageArea": 12000,
            "pipelineLength": 4800,
            "sensorType": "level",
            "status": "warning",
        },
        {
            "sensorId": "S003",
            "sensorName": "井点3",
            "latitude": 31.225,
            "longitude": 121.465,
            "installLocation": "徐汇区徐家汇",
            "monitoringRange": "600m半径",
            "drainageArea": 20000,
            "pipelineLength": 8000,
            "sensorType": "flow",
            "status": "normal",
        },
        {
            "sensorId": "S004",
            "sensorName": "井点4",
            "latitude": 31.24,
            "longitude": 121.49,
            "installLocation": "浦东新区陆家嘴",
            "monitoringRange": "800m半径",
            "drainageArea": 25000,
            "pipelineLength": 10000,
            "sensorType": "level_flow",
            "status": "normal",
        },
    ]

    @app.route("/", methods=["GET"])
    def serve_frontend():
        """托管前端原型页面"""
        return send_from_directory(frontend_dir, "index.html")

    @app.route("/api/health", methods=["GET"])
    def health_check():
        return jsonify({"status": "ok", "message": "backend running"})

    # ========== 传感器API ==========
    
    @app.route("/api/sensors", methods=["GET"])
    def list_sensors():
        """获取所有传感器"""
        return jsonify(sensors_data)

    @app.route("/api/sensors/active", methods=["GET"])
    def list_active_sensors():
        """获取在线传感器"""
        active = [s for s in sensors_data if s["status"] != "offline"]
        return jsonify(active)

    @app.route("/api/sensors/<sensor_id>", methods=["GET"])
    def get_sensor(sensor_id):
        """获取传感器详情"""
        sensor = next((s for s in sensors_data if s["sensorId"] == sensor_id), None)
        if sensor:
            return jsonify(sensor)
        return jsonify({"error": "Sensor not found"}), 404

    @app.route("/api/sensors/search", methods=["GET"])
    def search_sensors():
        """搜索传感器"""
        keyword = request.args.get("keyword", "").lower()
        result = [s for s in sensors_data if keyword in s["sensorName"].lower() or keyword in s["sensorId"].lower()]
        return jsonify(result)

    # ========== 数据API ==========

    @app.route("/api/data/timeseries/<sensor_id>", methods=["GET"])
    def get_timeseries(sensor_id):
        """获取时序数据"""
        # 生成模拟时序数据
        points = []
        now = datetime.now()
        for i in range(24):
            t = now - timedelta(hours=23-i)
            points.append({
                "timestamp": t.isoformat(),
                "level": 1.2 + 0.3 * (i % 5) / 5 + (i * 0.01),
                "flow": 15 + 5 * (i % 3) + (i * 0.2),
                "rainfall": 5 if i > 18 else 0,
                "isProcessed": True
            })
        return jsonify({
            "sensorId": sensor_id,
            "start": points[0]["timestamp"],
            "end": points[-1]["timestamp"],
            "count": len(points),
            "data": points
        })

    @app.route("/api/data/latest/<sensor_id>", methods=["GET"])
    def get_latest_data(sensor_id):
        """获取最新数据"""
        return jsonify({
            "sensorId": sensor_id,
            "timestamp": datetime.now().isoformat(),
            "level": 1.45,
            "flow": 18.5,
            "rainfall": 0,
            "isProcessed": True
        })

    @app.route("/api/data/recent/<sensor_id>", methods=["GET"])
    def get_recent_data(sensor_id):
        """获取最近数据"""
        limit = request.args.get("limit", 100, type=int)
        points = []
        now = datetime.now()
        for i in range(min(limit, 100)):
            t = now - timedelta(minutes=i*10)
            points.append({
                "timestamp": t.isoformat(),
                "level": 1.2 + 0.3 * ((i % 5) / 5),
                "flow": 15 + 5 * (i % 3),
                "isProcessed": True
            })
        return jsonify({
            "sensorId": sensor_id,
            "limit": limit,
            "data": list(reversed(points))
        })

    @app.route("/api/data/features/<sensor_id>", methods=["GET"])
    def get_data_features(sensor_id):
        """获取数据特征"""
        return jsonify({
            "sensorId": sensor_id,
            "windowSize": 24,
            "dryWeatherFlow": 10.5,
            "levelFluctuation": 0.85,
            "avgFlow": 15.2,
            "avgLevel": 1.45
        })

    # ========== ML API (代理到ML服务) ==========

    @app.route("/api/ml/health", methods=["GET"])
    def ml_health():
        """ML服务健康检查"""
        return jsonify({
            "status": "healthy",
            "service": "ML Service",
            "mlServiceAvailable": True
        })

    @app.route("/api/ml/analyze/<sensor_id>", methods=["POST"])
    def analyze_infiltration(sensor_id):
        """入流入渗分析"""
        model_type = request.args.get("modelType", "random_forest")
        return jsonify({
            "sensorId": sensor_id,
            "infiltrationVolume": 125.8,
            "infiltrationIndex": 8.39,
            "dryWeatherFlow": 10.5,
            "levelFluctuation": 0.85,
            "modelType": model_type,
            "confidence": 0.92,
            "featuresUsed": {
                "drainage_area": 15000,
                "pipeline_length": 6000,
                "dry_weather_flow": 10.5,
                "level_fluctuation": 0.85,
                "avg_flow": 15.2,
                "avg_level": 1.45
            },
            "featureImportance": {
                "drainage_area": 0.25,
                "pipeline_length": 0.20,
                "dry_weather_flow": 0.30,
                "level_fluctuation": 0.15,
                "avg_flow": 0.07,
                "avg_level": 0.03
            }
        })

    @app.route("/api/ml/predict/<sensor_id>", methods=["POST"])
    def predict_infiltration(sensor_id):
        """入流入渗预测"""
        data = request.get_json() or {}
        rainfall = data.get("rainfall", 10)
        duration = data.get("duration", 1)
        
        # 简单预测公式
        prediction = 50 + rainfall * duration * 1.5
        
        return jsonify({
            "sensorId": sensor_id,
            "predictedInfiltration": prediction,
            "rainfallInput": rainfall,
            "duration": duration,
            "predictionHorizon": 24,
            "modelVersion": "lstm_v1",
            "confidenceLower": prediction * 0.85,
            "confidenceUpper": prediction * 1.15
        })

    @app.route("/api/ml/analysis/<sensor_id>/latest", methods=["GET"])
    def get_latest_analysis(sensor_id):
        """获取最新分析结果"""
        return jsonify({
            "sensorId": sensor_id,
            "analysisTime": datetime.now().isoformat(),
            "infiltrationVolume": 125.8,
            "infiltrationIndex": 8.39,
            "modelType": "random_forest",
            "confidence": 0.92
        })

    @app.route("/api/ml/prediction/<sensor_id>/latest", methods=["GET"])
    def get_latest_predictions(sensor_id):
        """获取最新预测结果"""
        limit = request.args.get("limit", 10, type=int)
        predictions = []
        for i in range(min(limit, 5)):
            predictions.append({
                "sensorId": sensor_id,
                "predictionTime": (datetime.now() - timedelta(days=i)).isoformat(),
                "predictedInfiltration": 150 + i * 10,
                "rainfallInput": 20 + i * 5,
                "rainfallDuration": 2 + i,
                "targetTime": (datetime.now() + timedelta(days=1)).isoformat()
            })
        return jsonify(predictions)

    return app


if __name__ == "__main__":
    app = create_app()
    app.run(host="0.0.0.0", port=5000, debug=True)
