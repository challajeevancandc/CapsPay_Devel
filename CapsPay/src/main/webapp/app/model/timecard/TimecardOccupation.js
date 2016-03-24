Ext.define('CapsPay.model.timecard.TimecardOccupation', {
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
				name : 'description',
				type : 'string'
			},
			{
				name : 'JobTitle',
				type : 'string'
			},
			{
				name : 'isHideDriveTime',
				type : 'int'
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