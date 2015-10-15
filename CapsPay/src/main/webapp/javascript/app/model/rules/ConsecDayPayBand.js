Ext.define('CapsPay.model.rules.ConsecDayPayBand', {
	extend : 'Ext.data.Model',
	idProperty : 'consecutiveDayPayBandId',
	fields : [
			/* consec day pay band model for grid store */
			{
				name : 'consecutiveDayPayBandId',
				type : 'int'
			},
			{
				name : 'payBandName',
				type : 'string'
			},
			{
				name : 'description',
				type : 'string'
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
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			},
			
			
			/* consec day pay band details model for grid store */
			{
				name:'bandNum',
				type : 'int'
			},
			{
				name:'bandRepeatCount',
				type : 'int'
			},
			{
				name:'elapsedHrs',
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
				name:'idconsecDayPayBand',
				type : 'int'
			},
			{
				name:'effectiveDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.effectiveDate), Helper.getDefaultDateFormat());
				}
			}
			
			]

});