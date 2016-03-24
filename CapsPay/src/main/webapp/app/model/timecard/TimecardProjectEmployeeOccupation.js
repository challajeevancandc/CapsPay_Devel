Ext.define('CapsPay.model.timecard.TimecardProjectEmployeeOccupation', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'occupationId',
				type : 'int'
			},
			{
				name : 'projectEmployeeId',
				type : 'int'
			},
			{
				name : 'contractUnionScheduleOccupationId',
				type : 'int'
			},
			{
				name : 'occupationCode',
				type : 'string'
			},
			{
				name : 'payRate',
				type : 'float'
			},
			{
				name : 'rateUnits',
				type : 'string'
			},
			{
				name : 'hourlyOtRate',
				type : 'float'
			},
			{
				name : 'hourlyScaleRate',
				type : 'float'
			},
			{
				name : 'guaranteeHours',
				type : 'float'
			},
			{
				name : 'guaranteeDays',
				type : 'int'
			},
			{
				name : 'deleted',
				type : 'int'
			},
			{
				name : 'updateCount',
				type : 'int'
			},
			{
				name : 'updateUser',
				type : 'int'
			}
	]

});