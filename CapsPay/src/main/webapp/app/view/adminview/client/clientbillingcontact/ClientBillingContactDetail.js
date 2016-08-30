/**
 * Client - Client Billing Contact detail view .
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.client.clientbillingcontact.ClientBillingContactDetail', {
	extend : 'Ext.container.Container',
	xtype : 'client-clientbillingcontactdetail',
	title : 'Client Billing Contact',
	requires : ['Ext.container.Container', 'CapsPay.view.adminview.client.clientbillingcontact.ClientBillingContactDetailModel', 'CapsPay.view.adminview.client.clientbillingcontact.ClientBillingContactDetailController', 'CapsPay.view.adminview.client.clientbillingcontact.ClientBillingContactForm'],
	controller : 'client-clientbillingcontactdetail-viewctrl',
	viewModel : {
		type : 'client-clientbillingcontactdetail-viewmodel'
	},
	// added property to get the grid object and form
	// dynamically
	gridReference : 'clientBillingContactGrid',
	formReference : 'clientBillingContactForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		xtype : 'customgrid',
		// this model name property is used to add column level filter based
		// upon model data type
		modelName : 'CapsPay.model.client.ClientBillingContact',
		reference : 'clientBillingContactGrid',
		columns : [{
			xtype : 'rownumberer'
		}, {
			text : 'Client Billing Contact Id',
			minWidth : 120,
			hidden : true,
			dataIndex : 'clientBillingContactId'
		}, {
			text : 'Client Id',
			minWidth : 100,
			hidden : true,
			dataIndex : 'clientId'
		}, {
			text : 'Contact Type',
			minWidth : 300,
			hidden : false,
			dataIndex : 'addressType'
		}, {
			text : 'Contact Dear',
			minWidth : 300,
			hidden : true,
			dataIndex : 'contactDear'
		}, {
			text : 'Client Name',
			minWidth : 300,
			hidden : true,
			dataIndex : 'clientName'
		}, {
			text : 'Contact First',
			minWidth : 200,
			flex : 1,
			dataIndex : 'contactFirst'
		}, {
			text : 'Contact Last',
			minWidth : 200,
			flex : 1,
			dataIndex : 'contactLast'
		}, {
			text : 'Contact Title',
			minWidth : 200,
			dataIndex : 'contactTitle'
		}, {
			text : 'Address 1',
			minWidth : 150,
			dataIndex : 'address1'
		}, {
			text : 'Address 2',
			minWidth : 150,
			hidden : true,
			dataIndex : 'address2'
		}, {
			text : 'AM Customer Num',
			minWidth : 200,
			hidden : true,
			dataIndex : 'productionCompany'
		}, {
			text : 'Addr Type',
			minWidth : 150,
			hidden : true,
			dataIndex : 'addressType'
		}, {
			text : 'City',
			minWidth : 100,
			dataIndex : 'city'
		}, {
			text : 'State',
			minWidth : 100,
			dataIndex : 'state'
		}, {
			text : 'Zip',
			minWidth : 100,
			dataIndex : 'zip'
		}, {
			text : 'Country',
			minWidth : 100,
			hidden : true,
			dataIndex : 'country'
		}, {
			text : 'Phone 1',
			minWidth : 100,
			hidden : true,
			dataIndex : 'phone1'
		}, {
			text : 'Phone 2',
			minWidth : 100,
			hidden : true,
			dataIndex : 'phone2'
		}, {
			text : 'Fax',
			minWidth : 100,
			flex : 1,
			hidden : true,
			dataIndex : 'fax'
		}, {
			text : 'Email',
			minWidth : 130,
			hidden : true,
			dataIndex : 'email'
		}, {
			text : 'Worksite Employer',
			minWidth : 130,
			hidden : true,
			dataIndex : 'worksiteEmployer'
		}, {
			text : 'Check Address 1',
			minWidth : 130,
			hidden : true,
			dataIndex : 'checkAddressLine1'
		}, {
			text : 'Check Address 2',
			minWidth : 130,
			hidden : true,
			dataIndex : 'checkAddressLine2'
		}, {
			text : 'Check City',
			minWidth : 130,
			hidden : true,
			dataIndex : 'checkCity'
		}, {
			text : 'Check State',
			minWidth : 130,
			hidden : true,
			dataIndex : 'checkState'
		}, {
			text : 'Check Zip',
			minWidth : 130,
			hidden : true,
			dataIndex : 'checkZip'
		}, {
			text : 'Check Country',
			minWidth : 130,
			hidden : true,
			dataIndex : 'checkCountry'
		}, {
			text : 'Update Count',
			minWidth : 100,
			flex : 1,
			hidden : true,
			dataIndex : 'updateCount'
		}, {
			text : 'UpdateDatetime',
			minWidth : 100,
			flex : 1,
			hidden : true,
			dataIndex : 'updateDatetime'
		}, {
			text : 'Update User',
			minWidth : 100,
			flex : 1,
			hidden : true,
			dataIndex : 'updateUser'
		}],
		region : 'center',
		bind : {
			store : '{clientBillingContactList}'
		},
		flex : 1,
		split : true
	}, {
		xtype : 'client-clientbillingcontactform',
		url : 'clientBillingContactController/saveOrUpdateClientBillingContact',
		region : 'south',
		flex : 3,
		maxHeight : 650,
		split : true,
		collapsible : true,
		hideCollapseTool : true,
		header : false,
		permissionType : 'ClClientBillingContact',
		reference : 'clientBillingContactForm'
	}

	],
	listeners : {
		afterrender : 'populateClientBillingContactListBasedUponClient'
	}
});