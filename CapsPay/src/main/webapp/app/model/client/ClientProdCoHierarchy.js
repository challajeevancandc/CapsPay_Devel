Ext.define('CapsPay.model.client.ClientProdCoHierarchy', {
	extend : 'Ext.data.Model',
	idProperty : 'prodCoHierarchyId',
	fields : [{
		name : 'prodCoHierarchyId',
		type : 'int'
	}, {
		name : 'ccProdCo',
		type : 'int'
	}, {
		name : 'ccProject',
		type : 'int'
	}, {
		name : 'clientName',
		type : 'string'
	}, {
		name : 'projectName',
		type : 'string'
	}, {
		name : 'clientId',
		type : 'int'
	}, {
		name : 'projectId',
		type : 'int'
	}, {
		name : 'productionCompanyName',
		type : 'string'
	}, {
		name : 'producerName',
		type : 'string'
	}, {
		name : 'producerNumber',
		type : 'int'
	}, {
		name : 'majorClientName',
		type : 'string'
	}, {
		name : 'majorClientNumber',
		type : 'int'
	}, {
		name : 'orgType',
		type : 'string'
	}, {
		name : 'companyId',
		type : 'string'
	}]
});