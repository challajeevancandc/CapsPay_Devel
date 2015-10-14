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
			name : 'daycode',
			type : 'string'
		}, {
			name : 'r1100x',
			type : 'float'
		}, {
			name : 'r2150x',
			type : 'float'
		}, {
			name : 'r3200x',
			type : 'float'
		}, {
			name : 'r4Multiplier',
			type : 'int'
		}, {
			name : 'r4Hours',
			type : 'float'
		}, {
			name : 'r5Multiplier',
			type : 'int'
		}, {
			name : 'r5Hours',
			type : 'float'
		},
	
		{
			name : 'r6Multiplier',
			type : 'int'
		}, {
			name : 'r6Hours',
			type : 'float'
		}, {
			name : 'r7Multiplier',
			type : 'int'
		}, {
			name : 'r7Hours',
			type : 'float'
		}, {
			name : 'r8Multiplier',
			type : 'int'
		}, {
			name : 'r8Hours',
			type : 'float'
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
			name : 'travelMinCall',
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
		} 
	]

});