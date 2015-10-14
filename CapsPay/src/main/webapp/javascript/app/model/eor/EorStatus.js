/**
 * Eor Sui model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.eor.EorStatus', {
	extend : 'Ext.data.Model',
	idProperty : 'eorStatusId',
	fields : [
			{
				name : 'eorStatusId',
				defaultValue : 0,
				type : 'int'
			},
			{
				name : 'eorId',
				type : 'int'
			},
			{
				name : 'eorYear',
				type : 'string'
			},
			{
				name : 'status',
				type : 'string'
			},
			{
				name : 'updateCount',
				type : 'int'
			},
			{
				name : 'updateDatetime',
				type : 'date',
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			}, {
				name : 'updateUser',
				type : 'int'
			} ]
});