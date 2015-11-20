Ext.define('CapsPay.model.rules.OtLongDayRuleDetail', {
	extend : 'Ext.data.Model',
	idProperty : 'otLongDayRuleDetailId',
	fields : [

			/* OtLongDayRule detail model */
			{
				name : 'otLongDayRuleDetailId',
				type : 'int'
			},
			{
				name : 'otLongDayRuleId',
				type : 'int'
			},
			{
				name : 'effectiveDate',
				type : 'string'/*,
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.effectiveDate), Helper.getDefaultDateFormat());
				}*/
			},
			{
				name : 'bandNumber',
				type : 'int'
			},
			{
				name : 'intervals',
				type : 'int'
			},
			{
				name : 'lengthInMinutes',
				type : 'int'
			},
			{
				name : 'day5Type',
				type : 'string'
			},
			{
				name : 'day5Penalty',
				type : 'string'
			},
			{
				name : 'day6Type',
				type : 'string'
			},
			{
				name : 'day6Penalty',
				type : 'string'
			},
			{
				name : 'day7Type',
				type : 'string'
			},
			{
				name : 'day7Penalty',
				type : 'string'
			},
			{
				name : 'holidayType',
				type : 'string'
			},
			{
				name : 'holidayPenalty',
				type : 'string'
			},
			{
				name : 'deleted',
				type : 'int'
			}
			]

});