/**
 * Admin's setup - Benefit Group model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.BenefitGroup', {
	extend : 'Ext.data.Model',
	idProperty : 'benefitGroupId',
	fields : [
			{
				name : 'benefitGroupId',
				defaultValue : 0,
				type : 'int'
			},
			{
				name : 'benefitGroup',
				type : 'string'
			},
			{
				name : 'description',
				type : 'string'
			},
			{
				name : 'address1',
				type : 'string'
			},
			{
				name : 'address2',
				type : 'string'
			},
			{
				name : 'city',
				type : 'string'
			},
			{
				name : 'state',
				type : 'string'
			},
			{
				name : 'zip',
				type : 'string'
			},
			{
				name : 'country',
				type : 'string'
			},
			{
				name : 'phone1',
				type : 'string'
			},
			/*{
				name : 'phone2',
				type : 'string'
			},
			{
				name : 'fax',
				type : 'string'
			},*/
			{
				name : 'email',
				type : 'string'
			},
			{
				name : 'deleted',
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
				name : 'updateCount',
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