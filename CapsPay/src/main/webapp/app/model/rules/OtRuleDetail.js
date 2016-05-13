Ext.define('CapsPay.model.rules.OtRuleDetail', {
	extend : 'Ext.data.Model',
	idProperty : 'otRuleDetailId',
	fields : [ {
			name : 'otRuleDetailId',
			type : 'int'
		}, {
			name : 'otRuleHeaderId',
			type : 'int'
		}, {
			name : 'dayCode',
			type : 'string'		
		}, {
			name : 'goldTimeAfter',
			type : 'float'
		}, {
			name : 'isGoldTimeRound1stHour',
			type : 'int'
		}, {
			name : 'goldTimeMealDeductionIndicator',
			type : 'int'
		}, {
			name : 'isApplyOtCeiling',
			type : 'int'
		}, {
			name : 'isMidNightChangeIn',
			type : 'int'
		}, {
			name : 'isMidNightChangeOut',
			type : 'int'
		}, {
			name : 'pastMidNightPercent',
			type : 'float'
		}, {
			name : 'travelMinMultiplier',
			type : 'int'
		}, {
			name : 'travelMaxMultiplier',
			type : 'int'
		}, {
			name : 'isTravelMinCall',
			type : 'int'
		}, {
			name : 'otPremium',
			type : 'float'
		}, {
			name : 'travelOutsideMcCountsToGold',
			type : 'int'
		}, {
			name : 'shortWorkProrationPercent',
			type : 'float'
		}, {
			name : 'deleted',
			type : 'int'
		}, {
			name : 'hasMultiGoldTimeRule',
			type : 'int'
		}, {
			name: 'otRuleMultiplierDetailList'
		} 
	],
	
	hasMany: {
		model: 'OtRuleDetailMultiplier', name: 'otRuleMultiplierDetailList'
	}

});