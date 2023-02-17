/**
 * Client - Client Billing Contact model
 * 
 * @author kshahu
 */

Ext.define('CapsPay.model.client.ClientBillingContact', {
	extend : 'Ext.data.Model',
	idProperty : 'clientBillingContactId',
	fields : [{
		name : 'clientBillingContactId',
		defaultValue : 0,
		type : 'int'
	}, {
		name : 'clientId',
		type : 'int'
	}, {
		name : 'addressType',
		type : 'string',
		convert : function(v, record) {
			return (record.data.addressType == 'C') ? 'Additional' : 'Main';
		}
	}, {
		name : 'clientName',
		type : 'string'
	}, {
		name : 'amCustomerNumber',
		type : 'string'
	}, {
		name : 'address1',
		type : 'string'
	}, {
		name : 'address2',
		type : 'string'
	}, {
		name : 'city',
		type : 'string'
	}, {
		name : 'state',
		type : 'string'
	}, {
		name : 'zip',
		type : 'string'
	}, {
		name : 'country',
		type : 'string'
	}, {
		name : 'contactTitle',
		type : 'string'
	}, {
		name : 'contactDear',
		type : 'string'
	}, {
		name : 'contactFirst',
		type : 'string'
	}, {
		name : 'contactLast',
		type : 'string'
	}, {
		name : 'phone1',
		type : 'string'
	}, {
		name : 'phone2',
		type : 'string'
	}, {
		name : 'fax',
		type : 'string'
	}, {
		name : 'email',
		type : 'string'
	}, {
		name : 'productionCompany',
		type : 'string'
	}, {
		name : 'deleted',
		type : 'int'
	}, {
		name : 'updateDatetime',
		type : 'date',
		convert : function(v, record) {
			return Ext.util.Format.date(new Date(record.data.updateDatetime), Helper.getDefaultDateTimeFormat());
		}
	}, {
		name : 'updateCount',
		type : 'int'
	}, {
		name : 'updateUser',
		type : 'int'
	}, {
		name : 'userId',
		type : 'string'
	}, {
		name : 'worksiteEmployer',
		type : 'string'
	}, {
		name : 'checkAddressLine1',
		type : 'string'
	}, {
		name : 'checkAddressLine2',
		type : 'string'
	}, {
		name : 'checkCity',
		type : 'string'
	}, {
		name : 'checkState',
		type : 'string'
	}, {
		name : 'checkZip',
		type : 'string'
	}, {
		name : 'checkCountry',
		type : 'string'
	}, {
		name : 'isCpas',
		type : 'int'
	}, {
		name : 'isLajit',
		type : 'int'
	}, {
		name : 'isCapspay',
		type : 'int'
	}, {
		name : 'isEtc',
		type : 'int'
	}, {
		name : 'isProductionIncentives',
		type : 'int'
	}, {
		name : 'isLaborRelations',
		type : 'int'
	}, {
		name : 'isCommercialFreelancers',
		type : 'int'
	}, {
		name : 'isExecutives',
		type : 'int'
	}, {
		name : 'isFinance',
		type : 'int'
	}, {
		name : 'isFilmCommissionersOffice',
		type : 'int'
	}, {
		name : 'isProductionAccountants',
		type : 'int'
	}, {
		name : 'isSales',
		type : 'int'
	}, {
		name : 'isReceiveARCommunications',
		type : 'int'
	}, {
		name : 'isWorksite',
		type : 'int'
	}, {
		name : 'isStaffing',
		type : 'int'
	}]
});