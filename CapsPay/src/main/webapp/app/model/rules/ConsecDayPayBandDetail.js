Ext.define('CapsPay.model.rules.ConsecDayPayBandDetail', {
	extend : 'Ext.data.Model',
	idProperty : 'consecutiveDayPayBandDetailId',
	fields : [
			/* consec day pay band details model */
			{
				name:'consecutiveDayPayBandDetailId',
				type : 'int'
			},
			{
				name:'consecutiveDayPayBandId',
				type : 'int'
			},
			{
				name:'bandNumber',
				type : 'int'
			},
			{
				name:'bandRepeatCount',
				type : 'int'
			},
			{
				name:'elapsedHours',
				type : 'float'
			},
			{
				name:'payCode',
				type : 'string'
			},
			{
				name:'payRateSrc',
				type : 'string'
			},
			{
				name:'payHours',
				type : 'float'
			},
			{
				name:'pensionCode',
				type : 'string'
			},
			{
				name:'pensionHours',
				type : 'float'
			},
			{
				name:'effectiveDate',
				type : 'string'/*,
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.effectiveDate), Helper.getDefaultDateFormat());
				}*/
			}
			
			]

});