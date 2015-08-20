/**
 * setup - w/c group model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.WcGroup', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id',
				type : 'int'
			},
			{
				name : 'wcGroup',
				type : 'string'
			},
			{
				name : 'description',
				type : 'string'
			},
			{
				name : 'isOtPremium',
				type : 'int'
			},
			{
				name : 'isExcludeCorp',
				type : 'int'
			},
			{
				name : 'expRatio',
				type : 'float'
			},
			{
				name : 'expGlAcct',
				type : 'string'
			},
			{
				name : 'liaGlAcct',
				type : 'string'
			},
			{
				name : 'revGlAcct',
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
					return Ext.util.Format.date(new Date(
							record.data.updateDatetime), Helper
							.getDefaultDateTimeFormat());
				}
			},{
				name : 'wcGroupDesc',
				type : 'string',
				convert : function(v, record) {
					return record.get('wcGroup') + ' - '
							+ record.get('description')
				}
			} ]

});