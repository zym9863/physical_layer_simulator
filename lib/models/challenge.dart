enum ChallengeDifficulty {
  beginner,
  intermediate,
  advanced,
}

class Challenge {
  final String id;
  final String title;
  final String description;
  final ChallengeDifficulty difficulty;
  final int estimatedTime; // 分钟
  final List<String> objectives;
  final List<String> hints;
  final String gradingCriteria;
  final Map<String, dynamic> initialSetup;

  Challenge({
    required this.id,
    required this.title,
    required this.description,
    required this.difficulty,
    required this.estimatedTime,
    required this.objectives,
    required this.hints,
    required this.gradingCriteria,
    this.initialSetup = const {},
  });
}

class ChallengeLibrary {
  static List<Challenge> getChallenges() {
    return [
      Challenge(
        id: 'basic_connection',
        title: '基础连接挑战',
        description: '学习如何使用最少的设备连接两台PC，理解点对点连接的基本原理。',
        difficulty: ChallengeDifficulty.beginner,
        estimatedTime: 10,
        objectives: [
          '使用最少的设备连接两台PC',
          '成功发送数据包',
          '理解直连网络的工作原理',
        ],
        hints: [
          '两台PC可以直接用网线连接',
          '现代网卡支持自动交叉线检测',
          '检查连接状态指示灯',
        ],
        gradingCriteria: '使用设备数量、连接成功率、数据传输成功率',
      ),
      
      Challenge(
        id: 'hub_vs_switch',
        title: '集线器 vs 交换机对比',
        description: '通过实际操作理解集线器和交换机的区别，观察冲突域和广播域的概念。',
        difficulty: ChallengeDifficulty.beginner,
        estimatedTime: 15,
        objectives: [
          '分别使用集线器和交换机连接4台PC',
          '观察数据传输时的冲突现象',
          '比较两种设备的性能差异',
          '理解冲突域的概念',
        ],
        hints: [
          '集线器是半双工设备，所有端口共享带宽',
          '交换机每个端口都是独立的冲突域',
          '同时发送数据时观察传输效果',
        ],
        gradingCriteria: '网络拓扑正确性、冲突检测准确性、性能分析完整性',
      ),
      
      Challenge(
        id: 'five_pc_minimal',
        title: '5台PC最少设备连接',
        description: '使用最少的网络设备连接5台PC，要求所有PC都能相互通信。',
        difficulty: ChallengeDifficulty.intermediate,
        estimatedTime: 20,
        objectives: [
          '连接5台PC使其能够相互通信',
          '使用最少数量的网络设备',
          '确保网络的可靠性和效率',
          '分析网络的扩展性',
        ],
        hints: [
          '考虑使用交换机或集线器',
          '计算所需的端口数量',
          '考虑设备的性价比',
        ],
        gradingCriteria: '设备数量、连接成功率、网络效率、成本效益分析',
      ),
      
      Challenge(
        id: 'collision_diagnosis',
        title: '网络冲突诊断',
        description: '诊断一个频繁发生冲突的网络，找出问题原因并提出解决方案。',
        difficulty: ChallengeDifficulty.intermediate,
        estimatedTime: 25,
        objectives: [
          '识别网络中的冲突源',
          '分析冲突发生的原因',
          '提出有效的解决方案',
          '验证解决方案的有效性',
        ],
        hints: [
          '检查是否使用了集线器',
          '观察网络拓扑结构',
          '考虑设备的双工模式',
          '检查线缆连接质量',
        ],
        gradingCriteria: '问题识别准确性、解决方案有效性、改进效果验证',
      ),
      
      Challenge(
        id: 'distance_extension',
        title: '网络距离扩展',
        description: '设计一个跨越长距离的网络连接方案，理解信号衰减和中继的重要性。',
        difficulty: ChallengeDifficulty.intermediate,
        estimatedTime: 30,
        objectives: [
          '连接距离超过100米的两个网络段',
          '选择合适的信号放大设备',
          '确保信号质量和传输稳定性',
          '考虑成本和维护因素',
        ],
        hints: [
          '标准以太网线缆最大距离是100米',
          '中继器可以放大和再生信号',
          '光纤可以传输更远距离',
          '考虑环境因素对信号的影响',
        ],
        gradingCriteria: '距离计算准确性、设备选择合理性、信号质量保证',
      ),
      
      Challenge(
        id: 'hybrid_network',
        title: '混合网络设计',
        description: '设计一个包含不同类型设备的复杂网络，实现多种连接需求。',
        difficulty: ChallengeDifficulty.advanced,
        estimatedTime: 40,
        objectives: [
          '设计包含PC、服务器、打印机的网络',
          '使用多种类型的网络设备',
          '实现不同的连接速度需求',
          '确保网络的可扩展性和可管理性',
        ],
        hints: [
          '不同设备可能需要不同的连接速度',
          '考虑网络的层次结构',
          '规划未来的扩展需求',
          '考虑网络管理和维护',
        ],
        gradingCriteria: '网络设计合理性、性能优化程度、扩展性考虑、管理便利性',
      ),
      
      Challenge(
        id: 'fault_tolerance',
        title: '网络容错设计',
        description: '设计一个具有容错能力的网络，当某个设备故障时网络仍能正常工作。',
        difficulty: ChallengeDifficulty.advanced,
        estimatedTime: 35,
        objectives: [
          '设计冗余网络路径',
          '确保单点故障不影响整个网络',
          '实现自动故障切换',
          '平衡成本和可靠性',
        ],
        hints: [
          '考虑使用多个交换机',
          '设计备用连接路径',
          '避免单点故障',
          '考虑环路检测和防护',
        ],
        gradingCriteria: '容错设计完整性、故障恢复能力、成本控制合理性',
      ),
      
      Challenge(
        id: 'performance_optimization',
        title: '网络性能优化',
        description: '优化一个现有网络的性能，提高数据传输效率和响应速度。',
        difficulty: ChallengeDifficulty.advanced,
        estimatedTime: 45,
        objectives: [
          '分析现有网络的性能瓶颈',
          '提出性能优化方案',
          '实施优化措施',
          '验证优化效果',
        ],
        hints: [
          '检查网络拓扑结构',
          '分析流量分布',
          '考虑设备性能限制',
          '优化数据传输路径',
        ],
        gradingCriteria: '瓶颈分析准确性、优化方案有效性、性能提升程度',
      ),
    ];
  }
}