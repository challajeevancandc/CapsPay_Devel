/**
 * Main's eor - EorEmployee view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.eoremployee.EorEmployee', {
	extend : 'Ext.container.Container',
	xtype : 'eor-eoremployee',
	title : 'Eor Employee',
	requires : [
        'CapsPay.view.mainview.eor.eoremployee.EorEmployeeController', 
        'CapsPay.view.mainview.eor.eoremployee.EorEmployeeModel', 
        'CapsPay.view.mainview.eor.eoremployee.EorEmployeeData', 
		'CapsPay.view.mainview.eor.eoremployee.EorEmployeeStateW4', 
		'CapsPay.view.mainview.eor.eoremployee.EorEmployeeCorporation', 
		'CapsPay.view.mainview.eor.eoremployee.EorEmployeeTrustFund', 
		'CapsPay.view.mainview.eor.eoremployee.EorEmployeeGarnishments',
		'CapsPay.view.mainview.eor.eoremployee.EorEmployeeDeductions', 
		'CapsPay.view.mainview.eor.eoremployee.EorEmployeeDirectDeposit', 
		'CapsPay.view.mainview.eor.eoremployee.EorEmployeeClients',
		'CapsPay.view.mainview.eor.eoremployee.EorEmployeeEmergencyContact'
	],
	controller : 'eor-eoremployee-viewctrl',
	viewModel : {
		type : 'eor-eoremployee-viewmodel'
	},
	bodyPadding: 5,
	layout : {
		type : 'border',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		region : 'north',
		xtype : 'form',
		reference : 'eorEmployeeHeaderForm',
		layout : 'column',
		fieldDefaults : {
			labelSeparator : ''
		},
		items : [
		// ////////////////////////////First column starts here //////////////////////////////////////////
		{
			columnWidth : 1.76,
			xtype : 'container',
			margin : '5 0 0 10',
			maxWidth : 530,
			layout : {
				type : 'vbox',
				align : 'stretch',
				pack : 'start'
			},
			items : [{
				xtype : 'fieldcontainer',
				layout : {
					type : 'column',
					pack : 'start'
				},
				items : [{
					columnWidth : .40,
					xtype : 'combo',
					selectOnFocus : true,
					valueField : 'searchType',
					displayField : 'searchBy',
					reference : 'empSearchCombo',
					value : 'SSN',
					queryMode : 'local',
					forceSelection : true,
					bind : {
						store : '{eorEmployeeSearchComboList}'
					},
					listConfig : {
						minWidth : 300
					},
					name : '',
					listeners : {
						change : 'onEmpSearchComboSelect'
					}
				}, {
					columnWidth : .26,
					xtype : 'textfield',
					margin : '0 0 0 10',
					reference : 'txtSSN',
					width : '100%',
					maxWidth : 100,
					name : '',
					maskType : 'ssn',
					maskRe : /[+0-9]/,
					listeners : {
						specialkey : 'onEnterKeyPressed'
					}
				}, {
					columnWidth : .25,
					xtype : 'customtextfield',
					margin : '0 0 0 10',
					reference : 'txtEmployee',
					hidden : true,
					width : '100%',
					maxWidth : 100,
					name : '',
					listeners : {
						specialkey : 'onEnterKeyPressed'
					}
				}, {
					columnWidth : .25,
					xtype : 'customtextfield',
					margin : '0 0 0 5',
					reference : 'txtEmployee1',
					hidden : true,
					width : '100%',
					maxWidth : 100,
					name : '',
					listeners : {
						specialkey : 'onEnterKeyPressed'
					}
				}, {
					columnWidth : .30,
					xtype : 'combo',
					selectOnFocus : true,
					hidden : true,
					margin : '0 0 0 10',
					//fieldLabel : 'Customer Num',
					//labelWidth : 60,
					valueField : 'clientId',
					displayField : 'amCustomerNum',
					itemId : 'customerNumCombo',
					reference : 'customerNumCombo',
					emptyText : 'Enter minimum 4 Chars',
					hideTrigger : true,
					name : '',
					listConfig : {
						minWidth :60
					},
					queryMode : 'local',
					bind : {
						store : '{eorEmployeeCustomerNum}'
					},
					listeners : {
						specialkey : 'onCustomerNumSearch',
						select : 'onEorEmployeeCustomerNumSelect'
					}
				}, {
					xtype : 'button',
					margin : '0 0 0 5',
					text : 'Submit',
					listeners : {
						click : 'loadEorEmployeeList'
					}
				}]
			}]
		},
		// ////////////////////////////Second column starts here //////////////////////////////////////////
		{
			columnWidth : 0.45,
			xtype : 'container',
			margin : '5 0 0 10',
			layout : {
				type : 'vbox',
				align : 'stretch',
				pack : 'start'
			},
			items : [{
				xtype : 'container',
				layout : 'column',
				items : [{
					columnWidth : 1.0,
					maxWidth : 400,
					xtype : 'fieldcontainer',
					layout : 'vbox',

					items : [{
						xtype : 'hiddenfield',
						margin : '0 0 0 10',
						reference : 'txtEorEmployeeId',
						width : '100%',
						maxWidth : 100,
						name : 'eorEmployeeId'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Current Employee',
						labelWidth : 120,
						name : 'employeeName',
						reference : 'dspCurrentEmployee',
						fieldStyle : 'text-transform:uppercase'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Current Corporation',
						labelWidth : 120,
						margin : '-5 0 0 0',
						name : 'currentCorporation',
						reference : 'dspCurrentCorporation'
					}]
				}]
			}]

		}]
	}, {
		xtype : 'tabpanel',
		region : 'center',
		reference : 'eorEmployeeTabPanel',
		dockedItems : [{
			xtype : 'toolbar',
			dock : 'top',
			// enableOverflow : true,
			defaults : {
				xtype : 'button'
			},
			reference : 'tbEorEmployeeTab',
			items : [{
				text : 'Save',
				iconCls : 'save-icon',
				reference : 'tbSaveBtn',
				listeners : {
					click : 'onSaveBtnClick'
				}
			}, {
				text : 'Reload Employee',
				handler : 'onReloadEmployeeBtnClick',
				disabled : true,
				reference : 'onReloadEmployeeBtn'
			}, {
				text : 'Clear',
				reference : 'tbClearBtn',
				listeners : {
					click : 'onClearBtnClick'
				}
			}, {
				text : 'Delete',
				handler : 'onEorEmployeeDeleteBtnClick',
				iconCls : 'delete-icon',
				disabled : true,
				reference : 'tbDeleteBtn'
			}]
		}],
		items : [{
			xtype : 'eoremployee-data',
			reference : 'eorEmployeeData',
			title : 'Employee Data'
		}, {
			xtype : 'eoremployee-statew4',
			reference : 'stateW4Tab',
			title : 'State W4'
		}, {
			xtype : 'eoremployee-trustfund',
			reference : 'eorEmployeeTrustFundTab',
			hidden : true,
			title : 'Trust Fund'
		}, {
			xtype : 'eoremployee-garnishments',
			reference : 'garnishmentsTab',
			title : 'Garnishments'
		}, {
			xtype : 'eoremployee-deductions',
			reference : 'deductionsTab',
			title : 'Deductions'
		}, {
			xtype : 'eoremployee-directdeposit',
			reference : 'directDepositTab',
			title : 'Direct Deposit'
		}, {
			xtype : 'eoremployee-clients',
			reference : 'eorEmployeeClientsTab',
			title : 'Clients'
		},{
			xtype : 'eoremployee-emergencycontact',
			reference : 'eorEmployeeEmergencyContactTab',
			title : 'Emergency Contact'
		}],
		listeners : {
			tabchange : 'onTabChange'
		}
	}],
	listeners : {
		afterrender : 'onEorEmployeeDataRender'
	}
});