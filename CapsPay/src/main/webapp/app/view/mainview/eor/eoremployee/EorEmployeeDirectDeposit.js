/**
 * Main's eor - Eor Employee -> DirectDeposit view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.eoremployee.EorEmployeeDirectDeposit', {
	extend : 'Ext.container.Container',
	requires : ['Ext.container.Container', 'Ext.grid.filters.Filters'],
	xtype : 'eoremployee-directdeposit',
	// added property to get the grid object and form dynamically
	gridReference : 'eoremployeedirectdepositGrid',
	formReference : 'eoremployeedirectdepositForm',
	bodyPadding : '10 10 20 10',
	autoScroll : true,
	// End
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	items : [{
		xtype : 'form',
		border : false,
		bodyPadding : 5,
		margin : '5 5',
		defaults : {
			labelSeparator : '',
			labelWidth : 120
		},
		layout : {
			type : 'vbox',
			align : 'stretch',
			pack : 'start'
		},
		items : [{
			xtype : 'checkbox',
			fieldLabel : 'Direct Deposit',
			inputValue : 1,
			uncheckedValue : 0,
			anchor : '40%',
			maxWidth : 300,
			margin : '5 0 0 0',			
			itemId : 'isDirectDeposit',
			reference : 'isDirectDepositCb',
			name : 'isDirectDeposit'
		}, {
			xtype : 'grid',
			reference : 'eorEmployeeDirectDepositGrid',
			modelName : 'CapsPay.model.eor.EorEmployeeDirectDeposit',
			// margin : '5 0 0 0',
			// width : '85%',
			height : 150,
			border : true,
			autoScroll : true,
			columns : [{
				text : 'Order of Payment',
				dataIndex : 'sequence',
				// flex : 1,
				minWidth : 130
			}, {
				text : 'Bank Name',
				dataIndex : 'bankName',
				flex : 1,
				minWidth : 150
			}, {
				text : 'Account Type',
				dataIndex : 'accountType',
				// flex : 1,
				minWidth : 120
			}, {
				text : 'Bank Account',
				dataIndex : 'bankAccount',
				// flex : 1,
				minWidth : 130
			}, {
				text : 'Bank Route',
				dataIndex : 'bankRoute',
				// flex : 1,
				minWidth : 120
			}, {
				text : 'Limit Amount',
				dataIndex : 'limitAmount',
				// flex : 1,
				minWidth : 120,
				renderer : Ext.util.Format.numberRenderer('0.00')
			}],
			bind : {
				store : '{eorEmployeeDirectDepositListTab}'
			},
			listeners : {
				itemclick : 'onEorEmployeeDirectDepositGridSelection'
			},
			flex : 1,
			split : true
		}, {
			xtype : 'form',
			border : false,
			reference : 'eorEmployeeDirectDepositForm',
			url : 'eorEmployeeController/saveOrUpdateEorEmployeeDirectDeposit',
			items : [{
				xtype : 'fieldcontainer',
				margin : '5 0 0 0',
				layout : {
					type : 'hbox',
					pack : 'center'
				},
				items : [{
					xtype : 'button',
					text : 'Add / Update',
					reference : 'addEorEmployeeDirectDeposit',
					handler : 'onAddUpdateEorEmployeeDirectDepositBtnClick'// onSaveBtnClick
				}, {
					xtype : 'button',
					text : 'Clear',
					margin : '0 0 0 10',
					handler : 'onClearEorEmployeeDirectDepositBtnClick'
				}, {
					xtype : 'button',
					text : 'Delete',
					margin : '0 0 0 10',
					reference : 'deleteEorEmployeeDirectDeposit',
					disabled : true,
					handler : 'onDeleteEorEmployeeDirectDepositBtnClick'
				}]
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'eorEmployeePayment Id',
				hidden : true,
				reference : 'eorEmployeePaymentId',
				name : 'eorEmployeePaymentId',
				anchor : '70%'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'UpdateCount',
				hidden : true,
				name : 'updateCount',
				anchor : '70%'
			}, {
				xtype : 'numberfield',
				fieldLabel : 'Order of Payment',
				labelWidth : 120,
				minWidth : 290,
				minValue : 1,
				maxValue : 10,
				value : 1,
				hideTrigger: true,
		        keyNavEnabled: false,
		        mouseWheelEnabled: false,
				reference : 'sequence',
				name : 'sequence'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Bank Name',
				labelWidth : 120,
				minWidth : 290,
				maxLength : 45,
				allowBlank : false,
				reference : 'bankNameDD',
				name : 'bankName'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Bank Route',
				labelWidth : 120,
				minWidth : 290,
				maxLength : 9,
				allowBlank : false,
				reference : 'bankRouteDD',
				name : 'bankRoute'
			}, {
				xtype : 'container',
				// anchor : '100%',
				layout : {
					type : 'hbox',
					pack : 'start'
				},
				items : [{
					xtype : 'fieldcontainer',
					anchor : '100%',
					layout : {
						type : 'vbox',
						pack : 'start'
					},
					defaults : {
						labelWidth : 120,
						labelSeparator : ''
					},
					items : [{
						xtype : 'textfield',
						fieldLabel : 'Bank Account',
						// anchor : '40%',
						minWidth : 295,
						maxLength : 20,
						allowBlank : false,
						hideTrigger : true,
						keyNavEnabled : false,
						mouseWheelEnabled : false,
						vtype : 'number',
						name : 'bankAccount'
					}, {
						xtype : 'customnumberfield',
						fieldLabel : 'Limit Amount',
						// anchor : '40%',
						maxWidth : 300,
						reference : 'limitAmount',
						name : 'limitAmount'
					}]
				}, {
					xtype : 'fieldcontainer',
					anchor : '100%',
					layout : {
						type : 'vbox',
						pack : 'start'
					},
					defaults : {
						labelWidth : 100,
						labelSeparator : ''
					},
					items : [{
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Account Type',
						valueField : 'accType',
						displayField : 'accTypeDesc',
						queryMode : 'local',
						forceSelection : true,
						// anchor : '25%',
						maxWidth : 220,
						margin : '0 0 0 10',
						bind : {
							store : '{accountTypeList}'
						},
						name : 'accountType'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Prenote Status',
						// anchor : '25%',
						maxWidth : 220,
						margin : '5 0 0 10',
						name : 'preNoteStatus'
					}]
				}, {
					xtype : 'fieldcontainer',
					anchor : '100%',
					layout : {
						type : 'vbox',
						align : 'stretch',
						pack : 'start'
					},
					defaults : {
						labelSeparator : ''
					},
					items : [{
						xtype : 'checkbox',
						fieldLabel : 'Paperless Check Stub',
						inputValue : 1,
						uncheckedValue : 0,
						labelWidth : 130,
						margin : '0 0 0 10',
						minWidth : 300,
						name : 'isPaperlessCheckStub'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Prenote Status Date',
						// anchor : '30%',
						labelWidth : 130,
						minWidth : 300,
						margin : '5 0 0 10',
						name : 'preNoteStatusDate'
					}]
				}]
			}, {
				xtype : 'container',
				layout : 'hbox',
				padding : '5 5 0 0',
				// anchor : '80%',
				items : [{
					xtype : 'displayfield',
					fieldLabel : 'Updated Userid',
					name : 'userId'
				}, {
					xtype : 'tbspacer',
					width : 90
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Update Date',
					name : 'updateDatetime'
				}]
			}]
		}, {
			xtype : 'grid',
			reference : 'eorEmployeeDirectDepositNoteGrid',
			modelName : 'CapsPay.model.common.Notes',
			margin : '10 0 0 0',
			// width : '85%',
			height : 100,
			border : true,
			autoScroll : true,
			columns : [{
				text : 'Comment',
				dataIndex : 'note',
				flex : 1,
				minWidth : 350,
				cellWrap : true
			}, {
				text : 'By',
				dataIndex : 'userId',
				// flex : 1,
				minWidth : 120
			}, {
				text : 'Date',
				dataIndex : 'updateDatetime',
				// flex : 1,
				minWidth : 120
			}],
			bind : {
				store : '{eorEmployeeDirectDepositNoteList}'
			},
			flex : 1,
			split : true,
			listeners : {
				itemclick : 'onEorEmployeeDirectDepositNoteSelection'
			}
		}, {
			xtype : 'form',
			border : false,
			reference : 'eorEmployeeDirectDepositNoteForm',
			url : 'noteController/saveOrUpdateNote',
			items : [{
				xtype : 'fieldcontainer',
				margin : '5 0 0 0',
				layout : {
					type : 'hbox',
					pack : 'center'
				},
				items : [{
					xtype : 'button',
					text : 'Add / Update',
					reference : 'addEorEmployeeDirectDepositNote',
					handler : 'onAddUpdateEorEmployeeDirectDepositNoteBtnClick'// onSaveBtnClick
				}, {
					xtype : 'button',
					text : 'Clear',
					margin : '0 0 0 10',
					handler : 'onClearEorEmployeeDirectDepositNoteBtnClick'
				}, {
					xtype : 'button',
					text : 'Delete',
					margin : '0 0 0 10',
					disabled : true,
					reference : 'deleteEorEmployeeDirectDepositNote',
					handler : 'onDeleteEorEmployeeDirectDepositNoteBtnClick'
				}]
			}, {
				xtype : 'hiddenfield',
				fieldLabel : 'Note Id',
				name : 'textId',
				width : '80%'
			}, {
				xtype : 'hiddenfield',
				fieldLabel : 'Update Count',
				name : 'updateCount',
				width : '80%'
			}, {
				xtype : 'customtextarea',
				fieldLabel : 'Note',
				labelAlign : 'top',
				reference: 'txtddnote',
				itemId: 'txtddnote',
				// margin : '5 0 0 0',
				allowBlank : false,
				width : '70%',
				height : '20',
				name : 'note'
			}, {
				xtype : 'container',
				layout : 'hbox',
				padding : '5 5 0 0',
				// anchor : '80%',
				items : [{
					xtype : 'displayfield',
					fieldLabel : 'Updated Userid',
					name : 'userId'
				}, {
					xtype : 'tbspacer',
					width : 90
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Update Date',
					name : 'updateDatetime'
				}]
			}]
		}]
	}

	]

});