Ext.define('CapsPay.model.rules.OTLongDayRule', {
	extend : 'Ext.data.Model',
	fields : [
			/* OTLongDayRule model for grid store */
			{
				name : 'id',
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
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			},

			/* OTLongDayRule rules model */

			/* OTLongDayRule details rules model */
			{
				name : 'effectiveDate',
				type : 'date'
			},
			{
				name : 'bandNum',
				type : 'int'
			},
			{
				name : 'intervals',
				type : 'int'
			},
			{
				name : 'lengthMins',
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
				name : 'holType',
				type : 'string'
			},
			{
				name : 'holPenalty',
				type : 'string'
			}
			]

});