Ext.define('CapsPay.model.rules.OTLongDayRule', {
	extend : 'Ext.data.Model',
	fields : [
			/* OTLongDayRule model for grid store */
			{
				name : 'id'
			},
			{
				name : 'longDayName'
			},
			{
				name : 'description'
			},
			{
				name : 'numberOfHours'
			},
			{
				name : 'penaltyStartHours'
			},
			{
				name : 'elapsedHours'
			},
			{
				name : 'includeTravel'
			},
			{
				name : 'replaceHoursAfterPenalty'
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
			}

	/* OTLongDayRule rules model */

	]

});