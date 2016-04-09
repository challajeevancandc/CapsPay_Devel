/**
 * setup - w/c group details model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.WcGroupDetail', {
	extend : 'Ext.data.Model',
	idProperty : 'wcGroupDetailId',
	fields : [
			{
				name : 'wcGroupDetailId',
				type : 'int'
			},
			{
				name : 'wcGroupId',
				type : 'int'
			},
			{
				name : 'wcCodeId',
				type : 'int'
			},
			{
				name : 'wcCode',
				type : 'string'
			},
			{
				name : 'state',
				type : 'string'
			},
			{
				name : 'effectiveDate',
				type : 'string'/*,
				convert : function(v, record) {
					return Ext.util.Format.date(new Date(record.data.effectiveDate), Helper.getDefaultDateFormat());
				}*/
			},
			{
				name : 'importDatetime',
				type : 'date'
			},
			{
				name : 'importFileName',
				type : 'string'
			},
			{
				name : 'isBasedOnHours',
				type : 'int'
			},
			{
				name : 'isExcludeCorporations',
				type : 'int'
			},
			{
				name : 'rate',
				type : 'float'
			},
			{
				name : 'limit',
				type : 'float'
			},
			{
				name : 'subWorkersCompCode',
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
					return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
				}
			} ]

});