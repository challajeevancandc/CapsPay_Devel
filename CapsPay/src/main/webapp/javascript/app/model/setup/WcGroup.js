/**
 * setup - w/c group model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.WcGroup', {
	extend : 'Ext.data.Model',
	fields : [
			{
				name : 'id'
			},
			{
				name : 'wcGroup'
			},
			{
				name : 'description'
			},
			{
				name : 'isOtPremium'
			},
			{
				name : 'isExcludeCorp'
			},
			{
				name : 'expRatio'
			},
			{
				name : 'expGlAcct'
			},
			{
				name : 'liaGlAcct'
			},
			{
				name : 'revGlAcct'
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
			},{
				name : 'wcGroupDesc',
				type : 'string',
				convert : function(v, record) {
					return record.get('wcGroup') + ' - '
							+ record.get('description')
				}
			} ]

});