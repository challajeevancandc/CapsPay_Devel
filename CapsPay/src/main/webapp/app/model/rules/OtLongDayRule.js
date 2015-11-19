Ext.define('CapsPay.model.rules.OtLongDayRule', {
	extend : 'Ext.data.Model',
	idProperty : 'otLongDayRuleId',
	fields : [
			/* OtLongDayRule model for grid store */
			{
				name : 'otLongDayRuleId',
				type : 'int'
			},
			{
				name : 'longDayName',
				type : 'string'
			},
			{
				name : 'description',
				type : 'string'
			},
			{
				name : 'numberOfHours',
				type : 'float'
			},
			{
				name : 'penaltyStartHours',
				type : 'float'
			},
			{
				name : 'elapsedHours',
				type : 'int'
			},
			{
				name : 'includeTravel',
				type : 'int'
			},
			{
				name : 'replaceHoursAfterPenalty',
				type : 'int'
			},
			{
				name : 'isActive',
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
			},
			{
				name : 'userId',
				type : 'string'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			}
			]

});