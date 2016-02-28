/**
 * Main's eor - Eor Employee -> DirectDeposit view
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.eor.eoremployee.EorEmployeeDirectDeposit', {
	extend : 'Ext.container.Container',
	requires : [ 'Ext.container.Container', 'Ext.grid.filters.Filters' ],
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
	items : [ {
		xtype : 'form',
		border : false,
		// reference : 'eorEmployeeDirectDepositForm',
		bodyPadding : 5,
		margin : '5 0 0 0',
		defaults : {
			labelSeparator : '',
			labelWidth : 120
		},
		layout : {
			type : 'vbox',
			align : 'stretch',
			pack : 'start'
		},
		items : [ {
			xtype : 'checkbox',
			fieldLabel : 'Direct Deposit',
			inputValue : 1,
			uncheckedValue : 0,
			anchor : '40%',
			maxWidth : 300,
			margin : '5 0 0 0',
			name : 'directDeposit'
		}, {
			xtype : 'grid',
			reference : 'eorEmployeeDeductionGrid',
			modelName : 'CapsPay.model.eor.EorEmployeeDirectDeposit',
			// margin : '5 0 0 0',
			// width : '85%',
			height : 150,
			border : true,
			autoScroll : true,
			columns : [ {
				text : 'Order of Payment',
				dataIndex : 'orderofPayment',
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
				minWidth : 120
			} ],
			bind : {
				store : '{eorEmployeeDirectDepositListTab}'
			},
			flex : 1,
			split : true
		}, {
			xtype : 'form',
			border : false,
			reference : 'eorEmployeeDirectDepositForm',
			// url : 'eorEmployeeController/saveOrUpdateEorEmployeeDeduction',
			items : [ {
				xtype : 'fieldcontainer',
				margin : '5 0 0 0',
				layout : {
					type : 'hbox',
					pack : 'center'
				},
				items : [ {
					xtype : 'button',
					text : 'Add / Update',
					handler : 'onAddUpdateBtnClick'// onSaveBtnClick
				}, {
					xtype : 'button',
					text : 'Clear',
					margin : '0 0 0 10',
					handler : 'onClearBtnClick'
				}, {
					xtype : 'button',
					text : 'Delete',
					margin : '0 0 0 10',
					handler : 'onDeleteBtnClick'
				} ]
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Order of Payment',
				// margin : '5 0 0 0',
				anchor : '40%',
				maxWidth : 300,
				name : 'orderofPayment'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Bank Name',
				// margin : '5 0 0 0',
				anchor : '40%',
				maxWidth : 300,
				name : 'bankName'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Bank Route',
				// margin : '5 0 0 0',
				anchor : '40%',
				maxWidth : 300,
				name : 'bankRoute'
			}, {
				xtype : 'fieldcontainer',
				anchor : '100%',
				layout : {
					type : 'hbox',
					pack : 'start'
				},
				items : [ {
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
					items : [ {
						xtype : 'customtextfield',
						fieldLabel : 'Bank Amount',
						// margin : '5 0 0 0',
						anchor : '40%',
						maxWidth : 300,
						name : 'bankAmount'
					}, {
						xtype : 'customtextfield',
						fieldLabel : 'Limit Amount',
						// margin : '5 0 0 0',
						anchor : '40%',
						maxWidth : 300,
						name : 'limitAmount'
					} ]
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
					items : [ {
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Account Type',
						valueField : 'accType',
						displayField : 'accTypeDesc',
						queryMode : 'local',
						forceSelection : true,
						anchor : '30%',
						maxWidth : 300,
						margin : '0 0 0 10',
						bind : {
							store : '{accountTypeList}'
						},
						name : 'accountType'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Prenote Status',
						anchor : '30%',
						maxWidth : 300,
						margin : '5 0 0 10',
						name : 'prenoteStatus'
					} ]
				}, {
					xtype : 'fieldcontainer',
					anchor : '100%',
					layout : {
						type : 'vbox',
						pack : 'start'
					},
					defaults : {
						labelWidth : 150,
						labelSeparator : ''
					},
					items : [ {
						xtype : 'checkbox',
						fieldLabel : 'Is Paperless Check Stub',
						inputValue : 1,
						uncheckedValue : 0,
						margin : '0 0 0 10',
						name : 'isPaperlessCheckStub'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Prenote Status Date',
						anchor : '30%',
						maxWidth : 300,
						margin : '5 0 0 10',
						name : 'prenoteStatusDate'
					} ]
				} ]
			}, {
				xtype : 'container',
				layout : 'hbox',
				padding : '5 5 0 0',
				// anchor : '80%',
				items : [ {
					xtype : 'displayfield',
					fieldLabel : 'Updated Userid',
					name : 'updateUser'
				}, {
					xtype : 'tbspacer',
					width : 90
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Update Date',
					name : 'updateDatetime'
				} ]
			} ]
		}, {
			xtype : 'grid',
			reference : 'eorEmployeeDeductionNoteGrid',
			modelName : 'CapsPay.model.common.Notes',
			margin : '10 0 0 0',
			// width : '85%',
			height : 100,
			border : true,
			autoScroll : true,
			columns : [ {
				text : 'Comment',
				dataIndex : 'note',
				flex : 1,
				minWidth : 350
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
			} ],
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
			// url : 'noteController/saveOrUpdateNote',
			items : [ {
				xtype : 'fieldcontainer',
				margin : '5 0 0 0',
				layout : {
					type : 'hbox',
					pack : 'center'
				},
				items : [ {
					xtype : 'button',
					text : 'Add / Update',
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
				} ]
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
				// margin : '5 0 0 0',
				// width : '100%',
				height : '20',
				name : 'note'
			}, {
				xtype : 'container',
				layout : 'hbox',
				padding : '5 5 0 0',
				// anchor : '80%',
				items : [ {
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
				} ]
			} ]
		} ]
	}

	]

});