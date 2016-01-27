/**
 * Main's project - Project Employees form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectemployee.ProjectEmployeeForm',
{
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm', 'Ext.grid.plugin.RowEditing'],
	xtype : 'project-projectemployeeform',
	bodyPadding : '5 10 5 10',
	isClientEmpBtn : true,
	isEOREmpBtn : true,
	autoScroll : true,
	defaults : {
		xtype : 'customtextfield',
		layout : 'anchor'
	},
	fieldDefaults : {
		labelAlign : 'top',
		labelSeparator : ''
	},
	items : [
			 {
				xtype : 'form',
				border : false,
				reference : 'projectemployeesform',
				items : [
						/*
						 * hidden field value is used to save the form
						 */
						{
							xtype : 'hiddenfield',
							fieldLabel : 'Project Employee Id',
							maxWidth : 420,
							maxLength : 15,
							hidden : true,
							reference : 'txtProjectEmployeeId',
							name : 'projectEmployeeId'
						},
						{
							xtype : 'customtextfield',
							fieldLabel : 'UpdateCount',
							hidden : true,
							name : 'updateCount'
						},
						/* end */
						{
							xtype : 'fieldcontainer',
							anchor : '100%',
							layout : 'hbox',
							items : [
									{
										xtype : 'hiddenfield',
										fieldLabel : 'Employee Id',
										reference : 'txtEmployeeId',
										name : 'employeeId'
									},
									{
										xtype : 'customtextfield',
										fieldLabel : 'Last Name',
										labelWidth : 130,
										// margin : '0 0 0 10',
										width : '35%',
										maxWidth : 200,
										reference : 'txtLastName',
										name : 'lastName'
									},
									{
										xtype : 'customtextfield',
										fieldLabel : 'First Name',
										labelWidth : 130,
										margin : '0 0 0 10',
										width : '35%',
										maxWidth : 200,
										reference : 'txtFirstName',
										name : 'firstName'
									},
									{
										xtype : 'customtextfield',
										fieldLabel : 'SSN',
										labelWidth : 130,
										margin : '0 0 0 10',
										width : '25%',
										maxWidth : 100,
										reference : 'txtSSN',
										name : 'ssn'
									},
									{
										xtype : 'button',
										text : 'Lookup Employee',
										margin : '25 0 0 10',
										reference : 'btnLookupEmployee',
										handler : 'onLookupEmployeeBtnClick'
									},
									{
										xtype : 'button',
										text : 'Reimbursements',
										margin : '25 0 0 10',
										hidden : true,
										reference : 'btnReimbursement',
										handler : 'onReimbursementsBtnClick'
									} ]
						},
						{
							xtype : 'fieldcontainer',
							anchor : '100%',
							layout : 'hbox',
							items : [
									{
										xtype : 'combo',
										selectOnFocus : true,
										fieldLabel : 'Contract',
										labelWidth : 130,
										// margin : '0 0 0 10',
										width : '35%',
										maxWidth : 200,
										forceSelection : true,
										valueField : 'contractId',
										displayField : 'contractName',
										queryMode : 'local',
										reference : 'contractNameCmb',
										bind : {
											store : '{contractList}'
										},
										listConfig : {
											minWidth : 350
										},
										name : 'contractId',
										reference : 'contractNameCmb',
										listeners : {
											select : 'onContractSelect'
										}
									},
									{
										xtype : 'combo',
										selectOnFocus : true,
										fieldLabel : 'Union Local',
										labelWidth : 130,
										margin : '0 0 0 10',
										width : '35%',
										maxWidth : 130,
										bind : {
											store : '{contractUnionComboListByContractId}'
										},
										valueField : 'contractUnionId',
										displayField : 'unionId',
										queryMode : 'local',
										forceSelection : true,
										name : 'contractUnionId',
										reference : 'contractUnoinLocalCmb',
										listeners : {
											select : 'onContractUnionLocalSelect'
										}
									},
									{
										xtype : 'combo',
										selectOnFocus : true,
										fieldLabel : 'Schedule',
										labelWidth : 130,
										margin : '0 0 0 10',
										width : '25%',
										maxWidth : 130,
										bind : {
											store : '{contractUnionScheduleComboListByUnionId}'
										},
										valueField : 'contractUnionScheduleId',
										displayField : 'scheduleCode',
										queryMode : 'local',
										forceSelection : true,
										name : 'contractUnionScheduleId',
										reference : 'contractUnoinScheduleCmb',
										listeners : {
											select : 'onContractUnionLocalScheduleSelect'
										}
									} ]
						},
						{
							xtype : 'fieldcontainer',
							anchor : '100%',
							layout : 'hbox',
							items : [
									{
										xtype : 'combo',
										selectOnFocus : true,
										fieldLabel : 'Hire Location',
										labelWidth : 130,
										// margin : '0 0 0 10',
										width : '35%',
										maxWidth : 200,
										bind : {
											store : '{hireLocationComboList}'
										},
										listConfig : {
											minWidth : 300
										},
										queryMode : 'local',
										forceSelection : true,
										valueField : 'hireLocationId',
										displayField : 'hireLocationName',
										reference : 'hireLocationNameCmb',
										name : 'hireLocationId'/*,
										listeners : {
											change : 'onHireLocationSelect'
										}*/
									},
									{
										xtype : 'combo',
										selectOnFocus : true,
										fieldLabel : 'AM Dept',
										labelWidth : 130,
										margin : '0 0 0 10',
										width : '35%',
										maxWidth : 130,
										valueField : 'lookupId',
										displayField : 'value',
										queryMode : 'local',
										forceSelection : true,
										bind : {
											store : '{amDepartmentList}'
										},
										reference : 'amDepartmentCmb',
										name : 'departmentId'
									},
									{
										xtype : 'customtextfield',
										fieldLabel : 'Card Number',
										labelWidth : 130,
										margin : '0 0 0 10',
										width : '35%',
										maxWidth : 170,
										maxLength : 45,
										hidden : true,
										reference : 'txtCardNumber',
										name : 'cardNumber'
									}]
						},
						{
							xtype : 'fieldcontainer',
							anchor : '100%',
							layout : 'hbox',
							margin : '0 0 3 0',
							defaults : {
								xtype : 'checkbox',
								inputValue : 1,
								uncheckedValue : 0
							},
							items : [
									{

										fieldLabel : 'On Producer Week',
										labelWidth : 100,
										name : 'isOnProducerWeek'
									},
									{
										fieldLabel : 'Overtime Exempt',
										labelWidth : 100,
										margin : '0 0 0 10',
										name : 'isOvertimeExempt'
									},
									{
										fieldLabel : 'Allow Pay Below Scale',
										labelWidth : 130,
										margin : '0 0 0 10',
										name : 'isAllowPayBelowScale'
									},
									{
										fieldLabel : 'Pay Exp. on Sep. Check',
										labelWidth : 130,
										margin : '0 0 0 10',
										name : 'isPayExpenseSepCheck'
									}, {
										fieldLabel : 'Active',
										margin : '0 0 0 10',
										checked : true,
										name : 'isActive'
									} ]
						}
				]
			},
			{
				xtype : 'form',
				border : false,
				reference : 'projectemployeeoccupationform',
				margin : '10 0 0 0',
				items : [
						{
							xtype : 'fieldcontainer',
							// flex: 1,
							items : [ {
								xtype : 'grid',
								reference : 'occupationListGrid',
								// width : 382,
								height : 220,
								border : true,
								autoScroll : true,
								// selType: 'cellmodel',
								plugins : [ {
									ptype : 'rowediting',
									clicksToMoveEditor : 1,
									autoCancel : false,
									pluginId : 'rowediting',
									listeners : {
										beforeedit : 'onGridEditorBeforeEdit',
										canceledit : 'onGridEditorCancelEdit',
										edit : 'onGridEditorEdit'
									}

								} ],

								dockedItems : [ {
									xtype : 'toolbar',
									dock : 'top',
									id : 'expenseCSS',
									items : [
											{
												xtype : 'button',
												text : 'Add Occupation',
												reference : 'addEmployeeBtn',
												handler : 'addOccupation'
											},
											{
												xtype : 'button',
												text : 'Remove Occupation',
												itemId : 'removeEmployee',
												reference : 'removeEmployeeBtn',
												handler : 'removeOccupationBtnClick',
												disabled : true
											} ]
								} ],
								bind : {
									store : '{occupationListStore}'
								},

								columns : [
										{
											text : 'ProjectEmployeeOccupation Id',
											hidden : true,
											dataIndex : 'projectEmployeeOccupationId',
											minWIdth : 70
										},
										{
											header : 'Occupation',
											dataIndex : 'occupationCode',
											// flex : 1,
											minWidth : 200,
											editor : {
												xtype : 'combo',
												typeAhead : true,
												triggerAction : 'all',
												bind : {
													store : '{contractUnionScheduleOccupationComboListByScheduleId}'
												},
												listConfig : {
													minWidth : 350
												},
												valueField : 'occupationCode',
												displayField : 'occupationCode',
												tpl : Ext.create(
																'Ext.XTemplate',
																'<tpl for=".">',
																'<div class="x-boundlist-item">',
																'{occupationCode} - {description}',
																'</div>',
																'</tpl>'),
												queryMode : 'local',
												reference : 'contractUnoinScheduleOccupationCmb',
												forceSelection : true,
												name : 'occupationCode'
											}
										},
										{
											text : 'Pay Rate',
											minWidth : 150,
											columns : [
													{
														text : 'Studio',
														dataIndex : 'payRate',
														flex : 1,
														editor : {
															xtype : 'customnumberfield',
															reference : 'txtPayRate',
															decimalPrecision : 6,
															maxValue : 999999,
															maxLength : 20,
															name : 'payRate'
														}
													},
													{
														text : 'Distant',
														dataIndex : 'distantPayRate',
														flex : 1,
														editor : {
															xtype : 'customnumberfield',
															decimalPrecision : 6,
															maxValue : 999999,
															maxLength : 20,
															name : 'distantPayRate'
														}
													} ]
										},
										{
											text : 'Unit',
											dataIndex : 'rateUnits',
											minWIdth : 70,
											editor : {
												xtype : 'combobox',
												typeAhead : true,
												name : 'rateUnits',
												reference : 'cmbRateUnits',
												triggerAction : 'all',
												selectOnTab : true,
												store : [
														[ 'H', 'H' ],
														[ 'D', 'D' ],
														[ 'W', 'W' ] ],
												listeners : {
													change : 'onRateUnitSelect'
												}
											}
										},
										{
											xtype : 'checkcolumn',
											// hidden : true,
											header : 'Pay Prem. OT',
											reference : 'isPayPremiumOTColumn',
											dataIndex : 'isPayPremiumOT',
											// width: 60,
											editor : {
												xtype : 'checkbox',
												reference : 'cbIsPayPremiumOT',
												name : 'isPayPremiumOT',
												cls : 'x-grid-checkheader-editor'
											}
										},
										{
											text : 'OT Premium Based on (hrs)',
											minWIdth : 70,
											columns : [
													{
														text : 'Studio',
														// hidden : true,
														reference : 'payPremiumOTBasedOnColumn',
														dataIndex : 'payPremiumOTBasedOn',
														flex : 1,
														editor : {
															xtype : 'customnumberfield',
															decimalPrecision : 6,
															maxValue : 9999999,
															maxLength : 20,
															reference : 'txtPayPremiumOTBasedOn',
															name : 'payPremiumOTBasedOn'
														}
													},
													{
														text : 'Distant',
														// hidden : true,
														reference : 'distantPayPremiumOTBasedOnColumn',
														dataIndex : 'distantPayPremiumOTBasedOn',
														flex : 1,
														editor : {
															xtype : 'customnumberfield',
															decimalPrecision : 6,
															maxValue : 9999999,
															maxLength : 20,
															name : 'distantPayPremiumOTBasedOn'
														}
													} ]
										},
										{
											text : 'Hourly Pay',
											columns : [
													{
														text : 'Studio',
														// hidden : true,
														reference : 'hourlyPayRateColumn',
														dataIndex : 'hourlyPayRate',
														flex : 1,
														editor : {
															xtype : 'customnumberfield',
															decimalPrecision : 6,
															maxValue : 9999999,
															maxLength : 20,
															reference : 'txtHourlyPayRate',
															name : 'hourlyPayRate'
														}
													},
													{
														text : 'Distant',
														// hidden : true,
														reference : 'distantHourlyPayRateColumn',
														dataIndex : 'distantHourlyPayRate',
														flex : 1,
														editor : {
															xtype : 'customnumberfield',
															decimalPrecision : 6,
															maxValue : 9999999,
															maxLength : 20,
															reference : 'txtDistantHourlyPayRate',
															name : 'distantHourlyPayRate'
														}
													} ]
										},
										{
											text : 'Scale OT Rate',
											columns : [
													{
														text : 'Studio',
														// hidden : true,
														reference : 'hourlyOTRateColumn',
														dataIndex : 'hourlyOTRate',
														flex : 1,
														editor : {
															xtype : 'customnumberfield',
															decimalPrecision : 6,
															maxValue : 9999999,
															maxLength : 20,
															reference : 'txtHourlyOTRate',
															name : 'hourlyOTRate'
														}
													},
													{
														text : 'Distant',
														// hidden : true,
														reference : 'distantHourlyOTRateColumn',
														dataIndex : 'distantHourlyOTRate',
														flex : 1,
														editor : {
															xtype : 'customnumberfield',
															decimalPrecision : 6,
															maxValue : 9999999,
															maxLength : 20,
															name : 'distantHourlyOTRate'
														}
													} ]
										},
										{
											text : 'Gty Days',
											columns : [
													{
														text : 'Studio',
														dataIndex : 'guaranteeDays',
														flex : 1,
														editor : {
															xtype : 'customnumberfield',
															decimalPrecision : 0,
															maxValue : 7,
															maxLength : 1,
															reference : 'txtGuaranteeDays',
															name : 'guaranteeDays'
														}
													},
													{
														text : 'Distant',
														dataIndex : 'distantGuaranteeDays',
														flex : 1,
														editor : {
															xtype : 'customnumberfield',
															decimalPrecision : 0,
															maxValue : 7,
															maxLength : 1,
															name : 'distantGuaranteeDays'
														}
													} ]
										},
										{
											text : 'Gty Hours',
											columns : [
													{
														text : 'Studio',
														dataIndex : 'guaranteeHours',
														flex : 1,
														editor : {
															xtype : 'customnumberfield',
															decimalPrecision : 2,
															maxValue : 99,
															maxLength : 6,
															reference : 'txtGuaranteeHours',
															name : 'guaranteeHours'
														}
													},
													{
														text : 'Distant',
														dataIndex : 'distantGuaranteeHours',
														flex : 1,
														editor : {
															xtype : 'customnumberfield',
															decimalPrecision : 2,
															maxValue : 99,
															maxLength : 6,
															reference : 'txtDistantGuaranteeHours',
															name : 'distantGuaranteeHours'
														}
													} ]
										},

										// Prod Fee
										{
											text : 'Prod Fee',
											columns : [
													{
														text : 'Studio',
														dataIndex : 'productionFee',
														flex : 1,
														editor : {
															xtype : 'customnumberfield',
															decimalPrecision : 2,
															maxValue : 9999999,
															maxLength : 20,
															name : 'productionFee'
														}
													},
													{
														text : 'Distant',
														dataIndex : 'distantProductionFee',
														flex : 1,
														editor : {
															xtype : 'customnumberfield',
															decimalPrecision : 2,
															maxValue : 9999999,
															maxLength : 20,
															name : 'distantProductionFee'
														}
													} ]
										},
										{
											text : 'Unit',
											dataIndex : 'productionFeeUnits',
											minWIdth : 70,
											editor : {
												xtype : 'combobox',
												typeAhead : true,
												name : 'productionFeeUnits',
												reference : 'cmbproductionFeeUnits',
												triggerAction : 'all',
												selectOnTab : true,
												store : [
														[ 'H', 'H' ],
														[ 'D', 'D' ],
														[ 'W', 'W' ] ]
											}
										},
										{
											text : 'Prod Fee Cap',
											columns : [
													{
														text : 'Studio',
														dataIndex : 'productionFeeCap',
														flex : 1,
														editor : {
															xtype : 'customnumberfield',
															decimalPrecision : 2,
															maxValue : 9999999,
															maxLength : 20,
															name : 'productionFeeCap'
														}
													},
													{
														text : 'Distant',
														dataIndex : 'distantProductionFeeCap',
														flex : 1,
														editor : {
															xtype : 'customnumberfield',
															decimalPrecision : 2,
															maxValue : 9999999,
															maxLength : 20,
															name : 'distantProductionFeeCap'
														}
													} ]
										}/*,
										{
											text : 'deleted',
											hidden : true,
											dataIndex : 'deleted',
											minWIdth : 70,
											editor : {
												xtype : 'textfield',
												editable : false,
												reference : 'txtDeleted',
												name : 'deleted'
											}
										}*/],
								listeners : {
									select : 'onGridSelect',
									deselect : 'onGridDeselect'
								}
							} ]
						},

						{
							xtype : 'container',
							layout : 'hbox',
							defaults : {
								// padding : '5 0 0 5',
								labelSeparator : ''
							},
							items : [ {
								xtype : 'label',
								html : '',
								width : 105
							}, {
								xtype : 'label',
								text : 'Tk1',
								reference : 'tk1Label',
								labelWidth : 80,
								width : 80
							}, {
								xtype : 'label',
								text : 'Tk2',
								reference : 'tk2Label',
								labelWidth : 80,
								width : 80
							}, {
								xtype : 'label',
								text : 'Tk3',
								reference : 'tk3Label',
								labelWidth : 80,
								width : 80
							}, {
								xtype : 'label',
								text : 'Tk4',
								reference : 'tk4Label',
								labelWidth : 80,
								width : 80
							}, {
								xtype : 'label',
								text : 'Tk5',
								reference : 'tk5Label',
								labelWidth : 80,
								width : 80
							}, {
								xtype : 'label',
								text : 'Tk6',
								reference : 'tk6Label',
								labelWidth : 80,
								width : 80
							}, {
								xtype : 'label',
								text : 'Tk7',
								reference : 'tk7Label',
								labelWidth : 80,
								width : 80
							}, {
								xtype : 'label',
								text : 'Tk8',
								reference : 'tk8Label',
								labelWidth : 80,
								width : 80
							}, {
								xtype : 'label',
								text : 'Tk9',
								reference : 'tk9Label',
								labelWidth : 80,
								width : 80
							}, {
								xtype : 'label',
								text : 'Tk10',
								reference : 'tk10Label',
								labelWidth : 80,
								width : 80
							} ]
						}, {
							xtype : 'container',
							layout : 'hbox',
							defaults : {
								padding : '0 0 0 0',
								labelSeparator : ''
							},
							items : [ {
								xtype : 'label',
								html : 'Studio',
								width : 105
							}, {
								xtype : 'customtextfield',
								fieldLabel : '',
								maxlength : 15,
								width : 70,
								reference : 'tk1Default',
								name : 'tk1Default'
							}, {
								xtype : 'customtextfield',
								fieldLabel : '',
								margin : '0 0 0 10',
								maxlength : 15,
								width : 70,
								reference : 'tk2Default',
								name : 'tk2Default'
							}, {
								xtype : 'customtextfield',
								fieldLabel : '',
								margin : '0 0 0 10',
								maxlength : 15,
								width : 70,
								reference : 'tk3Default',
								name : 'tk3Default'
							}, {
								xtype : 'customtextfield',
								fieldLabel : '',
								margin : '0 0 0 10',
								maxlength : 15,
								width : 70,
								reference : 'tk4Default',
								name : 'tk4Default'
							}, {
								xtype : 'customtextfield',
								fieldLabel : '',
								margin : '0 0 0 10',
								maxlength : 15,
								width : 70,
								reference : 'tk5Default',
								name : 'tk5Default'
							}, {
								xtype : 'customtextfield',
								fieldLabel : '',
								margin : '0 0 0 10',
								maxlength : 15,
								width : 70,
								reference : 'tk6Default',
								name : 'tk6Default'
							}, {
								xtype : 'customtextfield',
								fieldLabel : '',
								margin : '0 0 0 10',
								maxlength : 15,
								width : 70,
								reference : 'tk7Default',
								name : 'tk7Default'
							}, {
								xtype : 'customtextfield',
								fieldLabel : '',
								margin : '0 0 0 10',
								maxlength : 15,
								width : 70,
								reference : 'tk8Default',
								name : 'tk8Default'
							}, {
								xtype : 'customtextfield',
								fieldLabel : '',
								margin : '0 0 0 10',
								maxlength : 15,
								width : 70,
								reference : 'tk9Default',
								name : 'tk9Default'
							}, {
								xtype : 'customtextfield',
								fieldLabel : '',
								margin : '0 0 0 10',
								maxlength : 15,
								width : 70,
								reference : 'tk10Default',
								name : 'tk10Default'
							} ]
						}, {
							xtype : 'container',
							layout : 'hbox',
							defaults : {
								padding : '5 0 0 0',
								labelSeparator : ''
							},
							items : [ {
								xtype : 'label',
								html : 'Distant',
								width : 105
							}, {
								xtype : 'customtextfield',
								fieldLabel : '',
								maxlength : 15,
								width : 70,
								reference : 'distantTk1Default',
								name : 'distantTk1Default'
							}, {
								xtype : 'customtextfield',
								fieldLabel : '',
								margin : '5 0 0 10',
								maxlength : 15,
								width : 70,
								reference : 'distantTk2Default',
								name : 'distantTk2Default'
							}, {
								xtype : 'customtextfield',
								fieldLabel : '',
								margin : '5 0 0 10',
								maxlength : 15,
								width : 70,
								reference : 'distantTk3Default',
								name : 'distantTk3Default'
							}, {
								xtype : 'customtextfield',
								fieldLabel : '',
								margin : '5 0 0 10',
								maxlength : 15,
								width : 70,
								reference : 'distantTk4Default',
								name : 'distantTk4Default'
							}, {
								xtype : 'customtextfield',
								fieldLabel : '',
								margin : '5 0 0 10',
								maxlength : 15,
								width : 70,
								reference : 'distantTk5Default',
								name : 'distantTk5Default'
							}, {
								xtype : 'customtextfield',
								fieldLabel : '',
								margin : '5 0 0 10',
								maxlength : 15,
								width : 70,
								reference : 'distantTk6Default',
								name : 'distantTk6Default'
							}, {
								xtype : 'customtextfield',
								fieldLabel : '',
								margin : '5 0 0 10',
								maxlength : 15,
								width : 70,
								reference : 'distantTk7Default',
								name : 'distantTk7Default'
							}, {
								xtype : 'customtextfield',
								fieldLabel : '',
								margin : '5 0 0 10',
								maxlength : 15,
								width : 70,
								reference : 'distantTk8Default',
								name : 'distantTk8Default'
							}, {
								xtype : 'customtextfield',
								fieldLabel : '',
								margin : '5 0 0 10',
								maxlength : 15,
								width : 70,
								reference : 'distantTk9Default',
								name : 'distantTk9Default'
							}, {
								xtype : 'customtextfield',
								fieldLabel : '',
								margin : '5 0 0 10',
								maxlength : 15,
								width : 70,
								reference : 'distantTk10Default',
								name : 'distantTk10Default'
							} ]
						} ]
			},
			{
				xtype : 'container',
				layout : 'hbox',
				padding : '5 5 0 0',
				items : [ {
					xtype : 'displayfield',
					fieldLabel : 'Last updated By'
				}, {
					xtype : 'displayfield',
					name : 'updateUser'
				}, {
					xtype : 'displayfield',
					labelSeparator : '',
					margin : '0 0 0 10',
					labelWidth : 15,
					fieldLabel : ' @ '
				}, {
					xtype : 'displayfield',
					margin : '0 0 0 10',
					name : 'updateDatetime'
				} ]
			} ]

});