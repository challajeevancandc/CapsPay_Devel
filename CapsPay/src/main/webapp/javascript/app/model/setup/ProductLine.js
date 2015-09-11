/**
 * setup - product line model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.ProductLine', {
	extend : 'Ext.data.Model',
	idProperty : 'productLineId',
	fields : [
			{
				name : 'productLineId',
				defalutValue : 0,
				type : 'int'
			},
			{
				name : 'productLine',
				type : 'string'
			},
			{
				name : 'description',
				type : 'string'
			},
			{
				name : 'status',
				type : 'string'
			},
			{
				name : 'accountMask',
				type : 'string'
			},
			{
				name : 'updateUser',
				type : 'int'
			},
			{
				name : 'updateCount',
				type : 'int'
			},
			{
				name : 'deleted',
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
			} ]

});