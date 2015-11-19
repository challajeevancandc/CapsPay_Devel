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
				name : 'userId',
				type : 'string'
			},
			{
				name : 'detailIndex',
				type : 'int'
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