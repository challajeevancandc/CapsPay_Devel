/**
 * Main's eor - EorEmployee view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.eoremployee.EorEmployee', {
	extend : 'Ext.container.Container',
	xtype : 'eor-eoremployee',
	title : 'Cost Group',
	requires : [ 'CapsPay.view.mainview.eor.eoremployee.EorEmployeeController',
			'CapsPay.view.mainview.eor.eoremployee.EorEmployeeModel',
			'CapsPay.view.mainview.eor.eoremployee.EorEmployeeData',
			'CapsPay.view.mainview.eor.eoremployee.EorEmployeeI9',
			'CapsPay.view.mainview.eor.eoremployee.EorEmployeeStateW4',
			'CapsPay.view.mainview.eor.eoremployee.EorEmployeeCorporation',
			'CapsPay.view.mainview.eor.eoremployee.EorEmployeeTrustFund',
			'CapsPay.view.mainview.eor.eoremployee.EorEmployeeGarnishments',
			'CapsPay.view.mainview.eor.eoremployee.EorEmployeeDeductions',
			'CapsPay.view.mainview.eor.eoremployee.EorEmployeeDirectDeposit',
			'CapsPay.view.mainview.eor.eoremployee.EorEmployeeClients' ],
	controller : 'eor-eoremployee-viewctrl',
	viewModel : {
		type : 'eor-eoremployee-viewmodel'
	},
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [ {
		region : 'north',
		maxHeight : 80,
		height : '12%',
		layout : 'vbox',
		defaults : {
			labelWidth : 100,
			width : '100%'
		},
		bodyPadding : 10,
		flex : 1,
		items : [ {
			xtype : 'fieldcontainer',
			layout : {
				type : 'hbox',
				pack : 'start'
			},
			items : [ {
				xtype : 'fieldcontainer',
				layout : {
					type : 'hbox',
					pack : 'start'
				},
				items : [ {
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'empSearch',
					displayField : 'empSearchParam',
					reference : 'empSearchCmb',
					value : 'SSN',
					queryMode : 'local',
					forceSelection : true,
					listConfig : {
						minWidth : 300
					},
					bind : {
						store : '{empSearchComboList}'
					},
					name : '',
					listeners : {
						select : 'onEmpSearchComboSelect'
					}
				}, {
					// width : 100,
					xtype : 'textfield',
					margin : '0 0 0 10',
					reference : 'txtSSN',
					width : '100%',
					maxWidth : 100,
					name : 'ssn',
					plugins : [ new CapsPay.util.InputTextMask('999-99-9999') ]
				}, {
					xtype : 'textfield',
					margin : '0 0 0 10',
					reference : 'txtEmployee',
					hidden : true,
					width : '100%',
					maxWidth : 100,
					name : ''
				}, {
					xtype : 'textfield',
					margin : '0 0 0 10',
					reference : 'txtEmployee1',
					hidden : true,
					width : '100%',
					maxWidth : 100,
					name : ''
				}, {
					xtype : 'button',
					text : 'Submit',
					margin : '0 0 0 10',
					listeners : {
						click : 'onSubmitBtnClick'
					}
				} ]
			}, {
				xtype : 'fieldcontainer',
				margin : '0 0 0 20',
				layout : 'vbox',
				defaults : {
					// labelWidth : 100,
					xtype : 'combo'
				},
				items : [ {
					xtype : 'displayfield',
					fieldLabel : 'Current Employee',
					labelWidth : 130,
					name : ''
				// labelStyle : 'visibility:hidden;'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Current Corporation',
					labelWidth : 130,
					margin : '-10 0 0 0',
					name : ''
				// labelStyle : 'visibility:hidden;'
				} ]
			} ]
		} ]
	}, {
		xtype : 'tabpanel',
		region : 'center',
		reference : 'eorEmployeeTabPanel',
		dockedItems : [ {
			xtype : 'toolbar',
			dock : 'top',
			enableOverflow : true,
			defaults : {
				xtype : 'button'
			},
			items : [ {
				text : 'Save',
				iconCls : 'save-icon',
				reference : 'tbSaveBtn',
				listeners : {
					click : 'onSaveBtnClick'
				}
			}, {
				text : 'Reload Employee',
				handler : 'onRefreshBtnClick',
				reference : 'refreshBtn'
			}, {
				text : 'Clear',
				reference : 'tbClearBtn',
				listeners : {
					click : 'onClearBtnClick'
				}
			}, {
				text : 'Delete',
				handler : 'onDeleteBtnClick',
				iconCls : 'delete-icon',
				reference : 'tbDeleteBtn'
			} ]
		} ],
		items : [ {
			xtype : 'eoremployee-data',
			reference : 'eorEmployeeData',
			title : 'Employee Data'
		}, {
			xtype : 'eoremployee-i9',
			title : 'I9'
		}, {
			xtype : 'eoremployee-statew4',
			title : 'State W4'
		}, {
			xtype : 'eoremployee-garnishments',
			title : 'Garnishments'
		}, {
			xtype : 'eoremployee-deductions',
			title : 'Deductions'
		}, {
			xtype : 'eoremployee-directdeposit',
			title : 'Direct Deposit'
		}, {
			xtype : 'eoremployee-clients',
			title : 'Clients'
		} ]
	}

	],

 listeners:{
 afterrender : 'onEorEmployeeDataRender'
}
});