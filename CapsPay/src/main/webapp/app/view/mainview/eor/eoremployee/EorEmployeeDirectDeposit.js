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
			xtype : 'fieldcontainer',
			margin : '5 0 0 0',
			layout : {
				type : 'hbox',
				pack : 'start'
			},
			defaults : {
				labelSeparator : ''
			},
			items : [{
				xtype : 'checkbox',
				fieldLabel : 'Direct Deposit',
				inputValue : 1,
				uncheckedValue : 0,
				maxWidth : 300,
				labelWidth : 120,
				itemId : 'isDirectDeposit',
				reference : 'isDirectDepositCb',
				name : 'isDirectDeposit'
			},{
				xtype : 'checkbox',
				fieldLabel : 'Paperless Check Stub',
				inputValue : 1,
				uncheckedValue : 0,
				maxWidth : 300,
				labelWidth : 120,
				margin : '0 0 0 40',
				itemId : 'isPaperlessCheckStub',
				reference : 'isPaperlessCheckStubCb',
				name : 'isPaperlessCheckStub'
			}]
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
			},{
				text : 'Split By',
				dataIndex : 'splitBy',
				//flex : 1,
				minWidth : 120,
				renderer: function(val, rec) {
					if (val == 'F') {
						return 'Flat';
					} else {
						return 'Percentage'
					}
				}
			}, {
				text : 'Flat Amount',
				dataIndex : 'limitAmount',
				// flex : 1,
				minWidth : 120,
				renderer : Ext.util.Format.numberRenderer('0.00')
			},{
				text : 'Percent Amount',
				dataIndex : 'percentAmount',
				// flex : 1,
				minWidth : 120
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
					handler : 'onAddUpdateEorEmployeeDirectDepositBtnClick'// onAddUpdateDDBtnClick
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
				xtype : 'container',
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
					xtype : 'numberfield',
					fieldLabel : 'Order of Payment',
					labelWidth : 120,
					width : 300,
					minValue : 1,
					maxValue : 3,
					hideTrigger: true,
			        keyNavEnabled: false,
			        mouseWheelEnabled: false,
					reference : 'sequence',
					disabled : true,
					name : 'sequence'
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'Bank Name',
					labelWidth : 120,
					width : 300,
					maxLength : 78,
					allowBlank : false,
					reference : 'bankNameDD',
					name : 'bankName'
				}, {
					xtype : 'customtextfield',
					fieldLabel : 'Bank Route',
					labelWidth : 120,
					width : 300,
					maxLength : 9,
					minLength : 8,
					allowBlank : false,
					reference : 'bankRouteDD',
					name : 'bankRoute',
                    maskRe: /[0-9]/,
                    stripCharsRe: /[^0-9]/,  // removes ASCII 160 and any non-digit
                    validator: function(value) {
                        return /^[0-9]+$/.test(value) ? true : 'Only numeric values are allowed';
                    },
                    listeners: {
                        afterrender: function(field) {
                            // Clean immediately when user types or pastes
                            field.inputEl.on('input', function () {
                                var raw  = field.getRawValue(),
                                cleaned = raw.replace(/[^0-9]/g, '');
                                if (raw !== cleaned) {
                                    field.setRawValue(cleaned);
                                }
                            });
                        }
                    }
				}, {
					xtype : 'textfield',
					fieldLabel : 'Bank Account',
					width : 300,
					maxLength : 17,
					allowBlank : false,
					name : 'bankAccount',
					reference : 'bankAccountDD',
                    maskRe: /[0-9]/,
                    stripCharsRe: /[^0-9]/,
                    validator: function(value) {
                        return /^[0-9]+$/.test(value) ? true : 'Only numeric values are allowed';
                    },
                    listeners: {
                        afterrender: function(field) {
                            // Clean immediately when user types or pastes
                            field.inputEl.on('input', function () {
                                var raw  = field.getRawValue(),
                                cleaned = raw.replace(/[^0-9]/g, '');
                                if (raw !== cleaned) {
                                    field.setRawValue(cleaned);
                                }
                            });
                        }
                    }
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Account Type',
					valueField : 'accType',
					displayField : 'accTypeDesc',
					queryMode : 'local',
					allowBlank : false,
					forceSelection : true,
					reference : 'accType',
					// anchor : '25%',
					width : 300,
					bind : {
						store : '{accountTypeList}'
					},
					value: 'C',
					name : 'accountType'
				}]
			}, {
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
						xtype : 'fieldcontainer',
						anchor : '100%',
						layout : {
							type : 'hbox',
							pack : 'start'
						},
						items : [{
							xtype: 'radiogroup',
					        fieldLabel: 'Split By Amount',
					        reference : 'splitBy',
					        margin : '0 0 0 10',
					        labelAlign : 'top',
					        columns: 1,
					        vertical: true,
					        listeners : {
								change : 'onSplitChange'
							},
					        items: [
					            { boxLabel: 'Flat Amount',  name: 'splitBy', inputValue: 'F' },
					            { boxLabel: 'Percent Amount', name: 'splitBy', inputValue: 'P' }
					        ]
						}, {
							xtype : 'fieldcontainer',
							anchor : '100%',
							layout : {
								type : 'vbox',
								pack : 'start'
							},
							defaults : {
								width : 100,
								margin : '-1 0 0 10'
							},
							items :[{
								xtype : 'displayfield',
								fieldLabel : 'Blank',
								style : 'visibility : hidden'
							}, {
								xtype : 'customnumberfield',
								reference : 'flatAmount',
								name : 'limitAmount'
							}, {
								xtype : 'numberfield',
								maxValue : 100,
								minValue : 0,
								allowDecimals : false,
								hideTrigger : true,
			                    keyNavEnabled : false,
			                    mouseWheelEnabled : false,
								reference : 'percentAmount',
								name : 'percentAmount'
							}]
						}]
					}]
				}, {
					xtype : 'fieldcontainer',
					anchor : '100%',
					layout : {
						type : 'vbox',
//						align : 'stretch',
						pack : 'start'
					},
					defaults : {
						labelSeparator : ''
					},
					items : [{
						xtype : 'customtextfield',
						fieldLabel : 'Last Name',
						width : 220,
						maxLength : 45,
						margin : '10 0 0 10',
						allowBlank : false,
						vtype : 'name',
						name : 'lastName',
						reference : 'ddTxtLastName',
						tabIndex : 2
					},{
						xtype : 'displayfield',
						fieldLabel : 'Blank',
						style : 'visibility : hidden'
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Prenote Status',
						width : 220,
						margin : '10 0 0 10',
						name : 'preNoteStatus',
						reference : 'preNoteStatus'	
					}, {
						xtype : 'displayfield',
						fieldLabel : 'Prenote Status Date',
						labelWidth : 130,
						width : 300,
						margin : '10 0 0 10',
						name : 'preNoteStatusDate',
						reference : 'preNoteStatusDate'	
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
	}]
});