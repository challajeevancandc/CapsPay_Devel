Ext.define('CapsPay.model.rules.ConsecDayPayBand', {
	extend : 'Ext.data.Model',
	fields : [
			/* consec day pay band model for grid store */
			{
				name : 'id'
			},
			{
				name : 'payBandName'
			},
			{
				name : 'description'
			},
			{
				name : 'isActive'
			},
			{
				name : 'deleted'
			},
			{
				name : 'updateCount'
			},
			{
				name : 'updateUser'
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
			
			
			/* consec day pay band details model for grid store */
			{
				name:'bandNum'
			},
			{
				name:'bandRepeatCount'
			},
			{
				name:'elapsedHrs'
			},
			{
				name:'payCode'
			},
			{
				name:'payRateSrc'
			},
			{
				name:'payHours'
			},
			{
				name:'pensionCode'
			},
			{
				name:'pensionHours'
			},
			{
				name:'idconsecDayPayBand'
			},
			{
				name:'effectiveDate',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(
							record.data.effectiveDate), Helper
							.getDefaultDateFormat());
				}
			}
			
			]

});