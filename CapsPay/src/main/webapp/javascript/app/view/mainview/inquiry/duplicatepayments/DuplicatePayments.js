/**
 * Main's inquiry - DuplicatePayments view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.inquiry.duplicatepayments.DuplicatePayments',
{
	extend : 'Ext.container.Container',
	xtype : 'inquiry-duplicatepayments',
	title : 'Monthly Wage Count',
	requires : [
			'Ext.container.Container',
			'CapsPay.view.mainview.inquiry.duplicatepayments.DuplicatePaymentsModel',
			'CapsPay.view.mainview.inquiry.duplicatepayments.DuplicatePaymentsController',
			'CapsPay.view.common.CustomForm' ],
	controller : 'inquiry-duplicatepayments-viewctrl',
	viewModel : {
		type : 'inquiry-duplicatepayments-viewmodel'
	},
	// added property to get the grid object and form
	// dynamically
	gridReference : 'duplicatePaymentsGrid',
	formReference : 'duplicatePaymentsForm',
	// End
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		region : 'north',
		maxHeight : 130,
		height : '25%',
		layout : 'vbox',
		defaults : {
			labelWidth : 100,
			width : '100%'
		},
		bodyPadding : 10,
		flex : 1,
		items : [ {
			xtype : 'fieldcontainer',
			layout : 'hbox',
			defaults : {
				labelWidth : 100,
				labelAlign : 'top',
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0
			},
			items : [ {
				fieldLabel : 'Payment Type',
				checked : true,
				name : ''
			}, {
				fieldLabel : 'All Batches',
				checked : true,
				margin : '0 0 0 10',
				name : ''
			}, {
				fieldLabel : 'Performance Type',
				margin : '0 0 0 10',
				name : ''
			} ]
		}, {
			xtype : 'fieldcontainer',
			layout : 'hbox',
			defaults : {
				labelWidth : 100,
				labelAlign : 'top',
				xtype : 'checkbox',
				inputValue : 1,
				uncheckedValue : 0
			},
			items : [ {
				fieldLabel : 'Cost Code',
				name : ''
			}, {
				xtype : 'tbspacer',
				width : 32
			}, {
				fieldLabel : 'CPJN',
				name : ''
			}, {
				xtype : 'tbspacer',
				width : 45
			}, {
				fieldLabel : 'All Projects',
				checked : true,
				name : ''
			}, {
				xtype : 'tbspacer',
				width : 45
			}, {
				xtype : 'datefield',
				fieldLabel : 'From',
				margin : '0 0 0 10',
				width : '20%',
				maxWidth : 200,
				name : ''
			}, {
				xtype : 'datefield',
				fieldLabel : 'To',
				margin : '0 0 0 10',
				width : '20%',
				maxWidth : 200,
				name : ''
			}, ]
		}

		]
	}, {
		xtype : 'customgrid',
		region : 'center',
		reference : 'duplicatePaymentsGrid',
		tbar : [ {
			xtype : 'button',
			text : 'Search',
			listeners : {
				click : 'onSearchBtnClick'
			}
		}, {
			xtype : 'button',
			text : 'Clear',
			listeners : {
				click : 'onClearBtnClick'
			}
		}, {
			xtype : 'button',
			text : 'CSV',
			listeners : {
				click : 'onCSVBtnClick'
			}
		}, '-' ],
		columns : [ {
			xtype : 'rownumberer',
			minWidth : 40
		}, {
			text : 'Idpay Card',
			dataIndex : 'id',
			minWidth : 100,
			// flex : 1,
			hidden : true
		}, {
			text : 'Last Name',
			dataIndex : 'lastName',
//			flex : 1,
			minWidth : 100,
		}, {
			text : 'First Name',
			dataIndex : 'firstName',
//			flex : 1,
			minWidth : 100,
		}, {
			text : 'SSN',
			dataIndex : 'ssn',
//			flex : 1,
			minWidth : 30,
		}, {
			text : 'Project',
			dataIndex : 'projectName',
//			flex : 1,
			minWidth : 40,
		}, {
			text : 'Batch',
			dataIndex : 'batch',
//			flex : 1,
			minWidth : 40,
		}, {
			text : 'Work Start Date',
			dataIndex : 'workStartDate',
//			flex : 1,
			minWidth : 100,
		}, {
			text : 'Performance Type',
			dataIndex : 'occCode',
//			flex : 1,
			minWidth : 100,
		}, {
			text : 'Payment Type',
			dataIndex : 'paymentType',
//			flex : 1,
			minWidth : 100,
		},{
			text : 'Cost Code',
			dataIndex : 'costCode',
//			flex : 1,
			minWidth : 50,
		},{
			text : 'CPJN',
			dataIndex : 'cpjn',
//			flex : 1,
			minWidth : 20,
		},{
			text : 'Units',
			dataIndex : 'PayUnits',
//			flex : 1,
			minWidth : 35,
		},{
			text : 'Pay Rate',
			dataIndex : 'payRate',
//			flex : 1,
			minWidth : 40,
		},{
			text : 'Pay Amount',
			dataIndex : 'payAmount',
//			flex : 1,
			minWidth : 80,
		},{
			text : 'Is Adjustment',
			dataIndex : 'isAdjustment',
//			flex : 1,
			hidden : true,
			minWidth : 100,
		},{
			text : 'Check Numbers Assigned',
			dataIndex : 'isCheckNumbersAssigned',
//			flex : 1,
			hidden : true,
			minWidth : 100,
		},{
			text : 'Batch Status',
			dataIndex : 'batchStatus',
//			flex : 1,
			hidden : true,
			minWidth : 100,
		} ],
		bind : {
			store : '{duplicatePaymentsList}'
		},
		flex : 1,
		split : true
	} ]
});