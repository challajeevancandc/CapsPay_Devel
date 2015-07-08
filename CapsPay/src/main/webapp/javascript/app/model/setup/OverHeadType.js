/**
 * Admin's setup - Over Head Type model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.OverHeadType', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'ideor'
			},
			{
				name : 'overheadType'
			},
			{
				name : 'description'
			},
			{
				name : 'updateUser'
			},
			{
				name : 'updateCount'
			},
			{
				name : 'deleted'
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
			{
				name : 'overheadTypeDesc',
				type : 'string',
				convert : function(v, record) {
					return record.get('overheadType') + ' - '
							+ record.get('description')
				}
			} ]

});