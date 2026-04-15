/**
 * Hour timecard view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.batch.timecards.hourtimecard.HourTimecard', {
	extend : 'Ext.form.Panel',
	xtype : 'batch-hourtimecard',
	requires : ['Ext.container.Container', 'CapsPay.view.mainview.batch.timecards.hourtimecard.HourTimecardController',
		'CapsPay.view.mainview.batch.timecards.hourtimecard.HourTimecardModel', 'CapsPay.view.common.CustomGrid',
		'CapsPay.view.common.ComboGrid', 'Ext.PagingToolbar','CapsPay.view.mainview.batch.timecards.MessagesListStore',
		'CapsPay.view.common.noteschatpanel.NotesChatPanel','CapsPay.store.NotesStore'],
	controller : 'batch-hourtimecard-viewctrl',
	viewModel : {
		type : 'batch-hourtimecard-viewmodel'
	},
	// plugins : 'viewport',
	layout : 'border',
	defaultSaveHandler: 'saveHourcardButton',
	tbar : [{
		xtype : 'fieldcontainer',
		reference : 'employeeDetailPanel',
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
			columnWidth : .25,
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
			margin : '0 0 0 10',
			reference : 'txtEmployee1',
			hidden : true,
			width : '100%',
			maxWidth : 100,
			name : '',
			listeners : {
				specialkey : 'onEnterKeyPressed'
			}
		}]
	}, {
		xtype : 'displayfield',
		style : 'font-weight : bold;',
		width : 400,
		labelStyle : 'font-weight : bold;',
		reference : 'projectInfoLbl'
	}, '->', {
		xtype : 'displayfield',
		style : 'font-weight : bold;',
		labelStyle : 'font-weight : bold;',
		reference : 'createdByInfoLbl'
	}, {
		xtype : 'tbseparator',
		reference : 'createdTabSeperator',
		hidden : true
	}, {
		xtype : 'displayfield',
		style : 'font-weight : bold;',
		labelStyle : 'font-weight : bold;',
		reference : 'computedByInfoLbl'
	}],

	items : [{
		xtype : 'form',
		reference : 'hourTimecardForm',
		layout : 'border',
		region : 'center',
		items : [{
			region : 'north', // position for region
			xtype : 'form',
			reference : 'employeePanel',
			height : 100,
			margin : '1 2 1 2',
			layout : 'vbox',

			items : [{
				xtype : 'fieldcontainer',
				margin : '5 5 5 5',
				layout : {
					type : 'hbox'
				},
				defaults : {
					labelAlign : 'top',
					labelStyle : 'font-weight : bold;',
					fieldCls : 'displayfield-hourcard',
					labelSeparator : ""
				},
				items : [{
					xtype : 'displayfield',
					fieldLabel : 'SSN',
					width : 100,
					name : 'ssn',
					reference : 'ssnField'
				},{
					xtype : 'displayfield',
					fieldLabel : 'Alternate ID',
					width : 100,
					name : 'clientEmployeeAlternateID',
					reference : 'clientEmployeeAlternateIDField'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Last Name',
					width : 150,
					name : 'lastName',
					reference : 'lastNameField'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'First Name',
					width : 150,
					name : 'firstName',
					reference : 'firstNameField'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Employee Type',
					width : 100,
					name : 'employeeType',
					reference : 'employeeTypeField'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Address',
					width : 200,
					name : 'fullAddress',
					reference : 'addressField'
				}, {
					xtype : 'displayfield',
					fieldLabel : 'Corporation Name',
					width : 120,
					name : 'corporationName',
					// hidden : true,
					reference : 'corporationNameField'
				},{
					xtype : 'displayfield',
					width : 150,
					fieldLabel : 'Agent Name',
					margin : '0 0 0 5',
					name : 'agentName',
					labelClsExtra : 'timecardCls',
					// hidden : true,
					reference : 'agentNameField'
				},{
					xtype : 'displayfield',
					fieldLabel : 'Agent Address',
					width : 250,
					name : 'agentAddress',
					labelClsExtra : 'timecardCls',
					// hidden : true,
					reference : 'agentAddressField'
				},
					{
						xtype : 'displayfield',
						fieldLabel : 'Paid Gross',
						width : 100,
						name : 'paidGross',
						labelClsExtra : 'timecardCls',
						// hidden : true,
						reference : 'paidGrossField'
					},
					{
						xtype : 'displayfield',
						fieldLabel : '',
						width : 100,
						name : 'isBatchDefault',
						labelClsExtra : 'timecardCls',
						hidden : true,
						reference : 'isBatchDefaultField'
					}]
			},{
				xtype : 'fieldcontainer',
				margin : '5 5 5 5',
				layout : {
					type : 'hbox'
				},
				items : [
					{
						xtype : 'combo',
						selectOnFocus : true,
						fieldLabel : 'Tax Frequency',
						margin : '0 0 0 5',
						forceSelection : false,
						width : 210,
						valueField : 'payFrequencyId',
						displayField : 'payFrequencyValue',
						queryMode : 'local',
						allowBlank : true,
						bind : {
							store : '{taxFrequencyComboList}'
						},
						name : 'payFrequency',
						reference : 'payFrequency',
						tabIndex : 7,
						fieldCls : '',
						labelStyle : 'font-weight : bold;'
					}, {
						xtype : 'button',
						margin : '0 0 0 10',
						text : 'Review Uploaded File',
						iconCls: 'x-fa fa-download',
						hidden : true,
						reference : 'importFileBtn',
						handler : 'onimportFileBtnClick'
					}]
			}]
		}, {
			region : 'south', // position for region
			xtype : 'form',
			height : 400,
			scrollable : true,
			bodyPadding : '10 10 0 10',
			reference : 'hourcardForm',
			split : true,
			collapsible : true,
			hideCollapseTool : true,
			header : false,
			margin : '1 2 1 2',
			tbar : [{
				text : 'First',
				handler : 'onFirstBtnClick'
			}, {
				text : 'Prev',
				handler : 'onPrevBtnClick'
			}, {
				text : 'Next',
				handler : 'onNextBtnClick'
			}, {
				text : 'Last',
				handler : 'onLastBtnClick'
			}, {
				text : 'New HourCard - Retain entries',
				reference : 'retainHourcardButton',
				handler : 'onHourCardRetainBtnClick'
			}, {
				text : 'New HourCard - Remove entries',
				reference : 'removeHourcardButton',
				handler : 'onHourCardRemoveBtnClick'
			}, {
				text : 'Revert to CREW',
				reference : 'revertToCrewButton',
				hidden : true,
				handler : 'onRevertToCrewBtnClick'
			}, {
				xtype : 'button',
				text : 'ViewW4Info',
				hidden : true,
				reference : 'w4InfoButton',
				handler : 'onW4InfoBtnClick'
			}],

			items : [{
				xtype : 'form',
				reference : 'hourCardForm',
				items : [{
					xtype : 'container',
					layout : {
						type : 'column',
						pack : 'start'
					},
					items : [
						{
							xtype : 'container',
							layout : 'vbox',
							flex : 2,
							defaults : {
								labelSeparator : ''
							},
							items : [
								{
									xtype : 'hiddenfield',
									value : 0,
									name : 'timecardHeaderId'
								},{
									xtype : 'hiddenfield',
									value : 0,
									name : 'timecardGrossId'
								},{
									xtype : 'hiddenfield',
									value : 0,
									name : 'timecardDayId'
								},
								{
									xtype : 'fieldcontainer',
									layout : 'hbox',
									anchor : '100%',
									width : 750,
									defaults : {
										layout : '100%',
										labelSeparator : ''
									},
									items : [
										{
											xtype : 'datefield',
											fieldLabel : 'Start of Week',
											hidden : true,
											width : 205,
											format : 'm/d/Y',
											reference : 'startOfWeekField',
											name : 'startOfWeek',
											selectOnFocus: true,
											tabIndex : 1
										}, {
											xtype : 'datefield',
											fieldLabel : 'Work Start Date',
											width : 205,
											format : 'm/d/Y',
											submitFormat : 'D m/d/Y',
											allowBlank : false,
											reference : 'workStartDateField',
											name : 'workStartDate',
											selectOnFocus: true,
											/*
                                             * itemId: 'workStartDateField', vtype: 'daterange', endDateField: 'workEndDateField',
                                             */
											listeners : {
												blur : 'onWorkStartDateBlur',
												focus : 'onWorkStartDateFocus'
											}
										}, {
											xtype : 'datefield',
											fieldLabel : 'Work End Date',
											width : 205,
											margin : '0 0 0 10',
											format : 'm/d/Y',
											submitFormat : 'D m/d/Y',
											allowBlank : false,
											selectOnFocus: true,
											reference : 'workEndDateField',
											name : 'workEndDate'
											/*
                                             * , itemId: 'workEndDateField', vtype: 'daterange', startDateField: 'workStartDateField'
                                             */
										},{
											xtype : 'combo',
											selectOnFocus : true,
											valueField : 'projectLocationId',
											displayField : 'locationCode',
											queryMode : 'local',
											margin : '0 0 0 10',
											// labelWidth : 90,
											forceSelection : true,
											allowBlank : false,
											fieldLabel : 'Work Location',
											reference : 'workLocationCombo',
											name : 'projectLocationId',
											bind : {
												store : '{workLocationComboList}'
											}
										}
									]
								}, {
									xtype : 'fieldcontainer',
									layout : 'hbox',
									defaults : {
										labelSeparator : ''
									},
									items : [{
										xtype : 'fieldcontainer',
										layout : 'hbox',
										width : 420,
										defaults : {
											labelSeparator : ''
										},
										items : [{
											xtype : 'combo',
											fieldLabel : 'Contract',
											selectOnFocus : true,
											allowBlank : false,
											forceSelection : true,
											name : 'contractId',
											valueField : 'contractId',
											displayField : 'contractName',
											queryMode : 'local',
											reference : 'contractCombo',
											bind : {
												store : '{contractComboList}'
											},
											width : 420,
											listConfig : {
												minWidth : 300
											},
											listeners : {
												select : 'onContractNameSelect'
											}
										},{
											xtype : 'displayfield',
											fieldLabel : 'Contract',
											selectOnFocus : true,
											allowBlank : false,
											forceSelection : true,
											reference : 'contractComboDspField',
											width : 420,
											labelClsExtra : 'timecardCls',
											fieldCls : 'displayfield-crew',
											hidden : true
										}]
									},{
										xtype : 'combo',
										margin : '0 0 0 10',
										// labelWidth : 90,
										fieldLabel : 'Union Local',
										selectOnFocus : true,
										allowBlank : false,
										forceSelection : true,
										bind : {
											store : '{unionLocalComboList}'
										},
										listConfig : {
											minWidth : 300
										},
										valueField : 'unionLocalId',
										displayField : 'unionId',
										queryMode : 'local',
										name : 'unionLocalId',
										reference : 'unionLocalCombo',
										listeners : {
											select : 'onUnionLocalSelect'
										}
									}]
								}, {
									xtype : 'fieldcontainer',
									layout : 'hbox',
									width : 700,
									defaults : {
										labelSeparator : ''
									},
									items : [{
										xtype : 'combo',
										margin : '0 0 0 0',
										width : 250,
										fieldLabel : 'Schedule',
										selectOnFocus : true,
										allowBlank : false,
										forceSelection : true,
										bind : {
											store : '{scheduleComboList}'
										},
										valueField : 'contractUnionScheduleId',
										displayField : 'scheduleCode',
										queryMode : 'local',
										name : 'contractUnionScheduleId',
										reference : 'scheduleCombo',
										listeners : {
											select : 'onScheduleSelect'
										}
									}, {
										xtype: 'combo',
										fieldLabel: 'Job Title',
										selectOnFocus: true,
										allowBlank: false,
										forceSelection: true,
										reference: 'jobTitleCombo',
										labelWidth: 70,
										width: 400,
										bind: {
											store: '{jobTitleComboList}'
										},
										valueField: 'contractUnionScheduleOccupationId',
										displayField: 'description',
										queryMode: 'local',
										name: 'contractUnionScheduleOccupationId',
										listeners: {
											select: 'onJobTitleSelect'
										},
										margin: '0 0 0 10'
									}]
								},{
									xtype: 'fieldcontainer',
									layout: 'hbox',
									width: 700,
									defaults: {
										labelSeparator: ''
									},
									items: [{
										xtype: 'container',
										layout: {
											type: 'hbox',
											align: 'middle'
										},
										items: [{
											xtype : 'checkbox',
											margin : '0 61 0 0',
											width : 60,
											fieldLabel : 'Hide Rate',
											inputValue : 1,
											uncheckedValue : 0,
											name : 'isHideRate',
											reference : 'hideRateCheckBox',
											listeners : {
												change : 'onHideRateChange'
											}
										}, {
                                            xtype : 'checkbox',
                                            margin : '0 0 0 10',
                                            width : 100,
                                            labelWidth : 80,
                                            fieldLabel : 'CFWT Exempt',
                                            inputValue : 1,
                                            uncheckedValue : 0,
                                            reference : 'isCwftExemptCheckBox',
                                            name : 'isCwftExempt'
                                        }, {
											xtype : 'checkbox',
											margin : '0 0 0 10',
											width : 165,
											labelWidth : 145,
											fieldLabel : 'Override Sick Time Hours',
											inputValue : 1,
											uncheckedValue : 0,
											name : 'isOverrideSickTimeHours',
											reference : 'overrideSickTimeHours',
											listeners : {
												change : 'onOverrideSickTimeHoursChange'
											}
										}, {
											xtype : 'checkbox',
											margin : '0 0 0 10',
											width : 110,
											fieldLabel : 'Sick Time Accrual',
											inputValue : 1,
											uncheckedValue : 0,
											reference : 'sickTimeAccrualCheckBox',
											name : 'isSickTimeAccrual',
											hidden : true
										}, {
											xtype : 'customnumberfield',
											fieldLabel : 'Calc. Rate',
											width : 190,
											labelWidth: 70,
											margin : '0 0 0 10',
											maxValue : 999999999,
											decimalPrecision : 4,
											name : 'payRate',
											reference : 'calculateRateField',
											listeners : {
												change : 'calculateAmount'
											}
										}]
									}]
								}, {
									xtype : 'fieldcontainer',
									layout : 'hbox',
									width : 750,
									defaults : {
										labelSeparator : ''
									},
									items : [{
										xtype : 'customnumberfield',
										fieldLabel : 'Pay Units',
										width : 190,
										// labelWidth : 90,
										// margin : '0 0 0 0',
										decimalPrecision : 4,
										reference : 'payUnitsField',
										name : 'payUnits',
										listeners : {
											change : 'calculateAmount'
										}
									}, {
										xtype : 'textfield',
										fieldLabel : 'Pay Type',
										margin : '0 0 0 10',
										labelWidth: 60, // Still needed for consistent layout
										width : 137,
										reference : 'payTypeTxtField',
										name : 'payType',
										listeners : {
											blur : 'getPayTypeDetailByPayType',
											specialkey : 'onEnterPayTypeDetailByPayType',
											change : 'onPayTypeValueChange'
										}
									}, {
										xtype : 'hiddenfield',
										fieldLabel : 'Pay Type Id',
										reference : 'payTypeIdTxtField',
										name : 'payTypeId'
									}, {
										xtype : 'button',
										iconCls : 'magnifier-icon',
										tooltip : 'Find PayType',
										width : 25,
										height : 23,
										listeners : {
											click : 'onFindPayTypeBtnClick'
										}
									}, {
										xtype : 'displayfield',
										margin : '5 0 0 10',
										width : 150,
										submitValue : false,
										fieldCls : 'displayfield-hourcard',
										reference : 'payTypeDescription',
										name : 'payTypeDescription'
									}, {
										xtype : 'hiddenfield',
										name : 'payTypeCodeDescription',// 'payTypeCode',
										reference : 'formPayTypeCodeDescription'
									}, {
										xtype: 'displayfield',
										value: 'AM/PM:',
										margin: '0 10 0 0',
										width: 50,
										reference: 'ampmLabel',
										style: {
											'font-weight': 'bold'
										}
									}, {
										xtype: 'numberfield',
										name: 'mp1Units',
										reference: 'mp1Units',
										hideTrigger: true,
										keyNavEnabled: false,
										mouseWheelEnabled: false,
										allowNegative: false,
										allowDecimals: false,
										maxValue: 99,
										value: '',
										width: 35,
										focusable: true
									}, {
										xtype: 'numberfield',
										name: 'mp2Units',
										reference: 'mp2Units',
										hideTrigger: true,
										keyNavEnabled: false,
										mouseWheelEnabled: false,
										allowNegative: false,
										allowDecimals: false,
										maxValue: 99,
										value: '',
										width: 35,
										margin: '0 0 0 10',
										focusable: true
									}]
								}, {
									xtype : 'fieldcontainer',
									layout : 'hbox',
									defaults : {
										labelSeparator : ''
									},
									items : [{
										xtype : 'customnumberfield',
										width : 190,
										fieldLabel : 'Scale',
										name : 'scale',
										readOnly : true,
										decimalPrecision : 4,
										reference : 'scaleField',
										listeners : {
											specialkey : 'onScaleEnter',
											change : 'calculateAmount'
										}
									}, {
										xtype : 'customnumberfield',
										width : 190,
										fieldLabel : 'Pay Amount',
										name : 'payAmount',
										disabled : true,
										margin : '0 0 0 10',
										labelWidth: 85,
										reference : 'payAmountField',
										listeners : {
											change : 'calculateAmount'
										}
									}, {
										xtype : 'checkbox',
										width : 120,
										//labelWidth : 100,
										margin : '0 0 0 10',
										fieldLabel : 'Override Amount',
										name : 'isOverridePayAmount',
										reference : 'overrideAmountCheckBox',
										inputValue : 1,
										uncheckedValue : 0,
										listeners : {
											change : 'onOverrideAmountChange'
										}
									}, {
										xtype : 'customnumberfield',
										margin : '0 0 0 10',
										width : 150,
										labelWidth : 90,
										fieldLabel : 'Pension Hours',
										reference : 'pensionHoursField',
										name : 'pensionHours'
									}]
								}, {
									xtype : 'fieldcontainer',
									layout : 'hbox',
									defaults : {
										labelSeparator : ''
									},
									items : [{
										xtype : 'customnumberfield',
										fieldLabel : 'Pension Gross',
										reference : 'pensionGrossField',
										disabled : true,
										margin : '0 0 0 0',
										width : 150,
										name : 'pensionGross'
									}, {
										xtype : 'customnumberfield',
										fieldLabel : 'Pension Units',
										reference : 'pensionUnitsField',
										disabled : true,
										margin : '0 0 0 10',
										width : 150,
										labelWidth : 80,
										name : 'pensionUnits'
									}, {
										xtype : 'customnumberfield',
										margin : '0 0 0 0',
										width : 150,
										labelWidth : 100,
										margin : '0 0 0 10',
										fieldLabel : 'Sick Time Hours',
										reference : 'sickTimeHoursField',
										name : 'sickTimeHours'
									}, {
										xtype : 'customtextfield',
										margin : '0 0 0 10',
										width : 250,
										labelWidth : 100,
										fieldLabel : 'Expense Location',
										maxLength : 50,
										reference : 'expenseLocationField',
										name : 'expenseLocation'
									}]
								}, {
									xtype : 'fieldcontainer',
									layout : 'hbox',
									defaults : {
										labelSeparator : ''
									},
									items : [{
										xtype : 'checkbox',
										fieldLabel : 'Auto Deduction Default',
										labelWidth : 100,
										margin : '0 0 0 5',
										width : '25%',
										maxWidth : 145,
										name : 'isAutoDeductionDefault',
										inputValue: 1,
										uncheckedValue: 0,
										reference: 'isAutoDeductionDefault',
										hidden : true,
										listeners: {
											change: 'onAutoDeductionDefaultChange'
										}
									}, {
										xtype : 'displayfield',
										margin : '5 0 0 10',
										width : 150,
										submitValue : false,
										fieldCls : 'displayfield-hourcard',
										reference : 'deductionType',
										name : 'deductionType',
										hidden : true
									}]
								}, {
									xtype : 'form',
									layout : 'vbox',
									items : [{
										xtype : 'fieldset',
										reference : 'trackingKeysFieldSet',
										margin: '-10 0 0 0',
										title : 'Tracking keys',
										layout : 'vbox',
										width : 700,
										items : [{
											xtype : 'fieldcontainer',
											layout : 'hbox',
											defaults : {
												labelSeparator : '',
												xtype : 'customtextfield',
												labelAlign : 'top',
												margin : '0 5 0 0',
												maxLength : 20,
												style : 'border-color:red',
												width : 120
											},
											items : [{
												fieldLabel : 'TK1',
												reference : 'tk1Name',
												name : 'tk1Value',
												enableKeyEvent:true,
												listeners: {
													specialKey: 'onTrackingKeysBlur'
												}
											}, {
												fieldLabel : 'TK2',
												reference : 'tk2Name',
												name : 'tk2Value',
												listeners: {
													specialKey: 'onTrackingKeysBlur'
												}
											}, {
												fieldLabel : 'TK3',
												reference : 'tk3Name',
												name : 'tk3Value',
												listeners: {
													specialKey: 'onTrackingKeysBlur'
												}
											}, {
												fieldLabel : 'TK4',
												reference : 'tk4Name',
												name : 'tk4Value',
												listeners: {
													specialKey: 'onTrackingKeysBlur'
												}
											}, {
												fieldLabel : 'TK5',
												reference : 'tk5Name',
												name : 'tk5Value',
												listeners: {
													specialKey: 'onTrackingKeysBlur'
												}
											}]
										}, {
											xtype : 'fieldcontainer',
											layout : 'hbox',
											defaults : {
												labelSeparator : '',
												xtype : 'customtextfield',
												labelAlign : 'top',
												margin : '0 5 0 0',
												style : 'border-color:red',
												width : 120
											},
											items : [{
												fieldLabel : 'TK6',
												reference : 'tk6Name',
												name : 'tk6Value',
												listeners: {
													specialKey: 'onTrackingKeysBlur'
												}
											}, {
												fieldLabel : 'TK7',
												reference : 'tk7Name',
												name : 'tk7Value',
												listeners: {
													specialKey: 'onTrackingKeysBlur'
												}
											}, {
												fieldLabel : 'TK8',
												reference : 'tk8Name',
												name : 'tk8Value',
												listeners: {
													specialKey: 'onTrackingKeysBlur'
												}
											}, {
												fieldLabel : 'TK9',
												reference : 'tk9Name',
												name : 'tk9Value',
												listeners: {
													specialKey: 'onTrackingKeysBlur'
												}
											}, {
												fieldLabel : 'TK10',
												reference : 'tk10Name',
												name : 'tk10Value',
												listeners: {
													specialKey: 'onTrackingKeysBlur'
												}
											}]
										}]
									}, {
										xtype : 'fieldset',
										width : 700,
										height : 160,
										margin : '0 0 0 0',
										title : 'Additional fields',
										reference: 'additionalFieldSet',
										collapsible : true,
										collapsed : true,
										layout : 'vbox',
										//tabIndex: -1,
										items : [{
											xtype : 'fieldcontainer',
											layout : 'hbox',
											defaults : {
												margin : '0 10 0 0',
												labelAlign : 'top',
											},
											items : [{
												xtype : 'combo',
												fieldLabel : 'Client/Production Job Number',
												selectOnFocus : true,
												reference : 'clientProdJobNumberCombo',
												bind : {
													store : '{clientProductionJobNumberComboList}'
												},
												listConfig : {
													minWidth : 300
												},
												valueField : 'clientProductionJobNumberId',
												displayField : 'productionJobNumberDescription',
												queryMode : 'local',
												name : 'clientProductionJobNumberId'
											}, {
												xtype : 'combo',
												fieldLabel : 'Work Zone',
												selectOnFocus : true,
												reference : 'workZoneCombo',
												bind : {
													store : '{workZoneComboList}'
												},
												listConfig : {
													minWidth : 300
												},
												valueField : 'workZone',
												displayField : 'workZoneDescription',
												/*
                                                 * tpl: Ext.create('Ext.XTemplate', '<tpl for=".">', '<div class="x-boundlist-item">', '{workZone} - {workZoneDescription}', '</div>', '</tpl>' ),
                                                 */
												queryMode : 'local',
												name : 'workZone'
											}, {
												xtype : 'checkbox',
												fieldLabel : 'On Production',
												inputValue : 1,
												name : 'isProduction',
												uncheckedValue : 0
											}]
										}, {
											xtype : 'fieldcontainer',
											layout : 'hbox',
											defaults : {
												margin : '0 10 0 0',
												labelAlign : 'top',
											},
											items : [{
												xtype : 'textfield',
												fieldLabel : 'Voucher #',
												maxLength : 15,
												name : 'voucherNumber'
											}, {
												xtype : 'combo',
												fieldLabel : 'Work Status',
												selectOnFocus : true,
												reference : 'workStatusCombo',
												bind : {
													store : '{workStatusComboList}'
												},
												listConfig : {
													minWidth : 300
												},
												valueField : 'workStatusDescription',
												displayField : 'workStatusDescription',
												/*
                                                 * tpl: Ext.create('Ext.XTemplate', '<tpl for=".">', '<div class="x-boundlist-item">', '{workStatus} - {workStatusDescription}', '</div>', '</tpl>' ),
                                                 */
												queryMode : 'local',
												name : 'workStatus',
												listeners : {
													change : 'onChangeWorkStatus'
												}
											}, {
												xtype : 'numberfield',
												minValue : 0, // prevents negative numbers
												// Remove spinner buttons, and arrow key and mouse wheel listeners
												hideTrigger : true,
												keyNavEnabled : false,
												mouseWheelEnabled : false,
												width : 50,
												maxLength : 1,
												maxValue : 8,
												fieldLabel : 'Day',
												reference : 'dayField',
												name : 'day'
											}]
										}]
									},{
										fieldLabel : 'Source',
										reference : 'source',
										hidden : true,
										name : 'source'
									}]
								}
							]
						}, {
							xtype: 'container',
							//margin: '0 0 0 10',
							layout: 'vbox',
							flex: 1,
							defaults: {
								//labelWidth: 100,
								//labelSeparator: ''
							},
							items: [
								{
									xtype: 'fieldset',
									title: 'Notes',
									reference: 'notesFieldset',
									layout: 'fit',
									margin: '0 0 0 0',
									width: 460,
									height: 120,
									collapsible : true,
									collapsed : true,
									items: [{
										xtype: 'noteschatpanel',
										reference: 'chatPanel',
									}]
								},{
									xtype: 'grid',
									itemId: 'messageGrid',
									reference: 'messagesListGrid',
									width: 460,
									height: 280,
									margin: '10 0 5 0',
									flex: 1,
									scrollable: true,
									title: 'Errors and Warnings',
									border : true,
									store: {
										type: 'messagegridstore'
									},
									columns: [
										{
											xtype: 'checkcolumn',
											dataIndex: 'selected',
											width: 30,
											hideable: false,
											stopSelection: false, // Optional: allow row selection even if checkbox is disabled
											processEvent: function(type, view, cell, recordIndex, cellIndex, e, record, row) {
												if (record.get('disabled')) {
													return false; // prevent all interactions if disabled
												}
												return Ext.grid.column.Check.prototype.processEvent.apply(this, arguments);
											}
										},
										{
											dataIndex: 'severity',
											text: 'Type',
											width: 65,
											renderer: 'renderTypeIcon'
										},
										{
											dataIndex: 'message',
											text: 'Message',
											flex: 1,
											tdCls: 'wrap-text',
											renderer: 'renderMessageColumn'
										}
									],
									tbar: [{
										xtype: 'button',
										text: 'Resolve All Warnings',
										iconCls: 'x-fa fa-check',
										reference: 'resolveWarningsButton',
										handler: 'onResolveWarningsClick'
									}, {
										xtype: 'button',
										text: 'Resolve All Errors',
										iconCls: 'x-fa fa-check',
										reference: 'resolveErrorsButton',
										handler: 'onResolveErrorsClick'
									}]
								}
							]
						}
					]
				}, {
					xtype : 'panel',
					margin : '5 0 5 0',
					// flex : 1,
					width : '100%',
					buttonAlign : 'center',
					buttons : [{
						xtype : 'button',
						margin : '0 0 0 5',
						text : 'Save New',
						itemId:'saveandNewBtn',
						reference : 'saveAsNewButton',
						handler : 'onSaveAsNewBtnClick'
					}, {
						xtype : 'button',
						margin : '0 0 0 5',
						text : 'Update',
						reference : 'updateButton',
						handler : 'onUpdateBtnClick'
					}, {
						xtype : 'button',
						margin : '0 0 0 5',
						text : 'Delete',
						reference : 'deleteButton',
						handler : 'onDeleteBtnClick'
					}, {
						xtype : 'button',
						margin : '0 0 0 5',
						text : 'Update CC',
						reference : 'updateCCButton',
						handler : 'onUpdateCCBtnClick'
					}]
				}]
			}]
		}, {
			region : 'center', // center region is required, no width/height specified
			xtype : 'grid',
			itemId : 'hourcardGrid',
			scrollable : true,
			bind : {
				store : '{hourTimecardList}'
			},
			reference : 'hourcardGrid',
			/*
			 * viewConfig : { // based upon adjustment change the row // color of grid row getRowClass : function(record, rowIndex, rowParams, store) { if((Helper.getCurrentClientData().isForceNoFringeCalc != 1) && record.get('payTypeCode').startsWith('FR-') && me.isEnableFringes) { return
			 * 'bw-TextField-Disabled'; } else if((Helper.getCurrentClientData().isForceNoFringeCalc != 1) && !record.get('payTypeCode').startsWith('FR-') && !me.isEnableFringes) { return 'bw-TextField-Disabled'; } else { return 'bw-TextField'; } } },
			 */
			selModel : {
				selType : 'checkboxmodel',
				listeners: {
					selectionchange: 'onSelectHourcardGridRow'
				}
			},
			columns : [{
				text : 'Work Start Date',
				dataIndex : 'workStartDate',
				width : 125,
				renderer : function(value, cellMetadata, record) {
					if (value != null)
						return Ext.util.Format.date(value + ' ', 'D m/d/Y');
				}
			}, {
				text : 'Work End Date',
				dataIndex : 'workEndDate',
				reference : 'workEndDate',
				width : 125,
				renderer : function(value, cellMetadata, record) {
					if (value != null)
						return Ext.util.Format.date(value + ' ', 'D m/d/Y');
				}
			}, {
				text : 'Work Location',
				dataIndex : 'locationCode',
				width : 125
			}, {
				text : 'Union Local',
				dataIndex : 'unionId',
				width : 125
			}, {
				text : 'Job Title',
				dataIndex : 'occupationDescription',
				flex : 1,
				minWidth : 200
			}, {
				text : 'Pay Type',
				dataIndex : 'payTypeCodeDescription',// 'payTypeCode',
				width : 140
			}, {
				text : 'Meal Penalty',
				dataIndex : 'isMealCon',// 'isMealPenalty',
				width : 140,
				hidden : true,
				reference : 'mealPenalty'
			}, {
				text : 'CPJN',
				dataIndex : 'productionJobNumberDescription',
				align : 'center',
				width : 125,
				renderer : function(value, metaData, record) {
					var productionJobNumberDescription = record.get('productionJobNumberDescription');
					return (productionJobNumberDescription == null || productionJobNumberDescription == ":") ? "" : productionJobNumberDescription;
				}
			}, {
				text : 'Scale',
				dataIndex : 'scale',
				align : 'right',
				renderer : Ext.util.Format.numberRenderer('0.000'),
				width : 100
			}, {
				text : 'Rate',
				dataIndex : 'payRate',
				align : 'right',
				renderer : Ext.util.Format.numberRenderer('0.000000'),
				width : 100
			}, {
				text : 'Units',
				dataIndex : 'payUnits',
				align : 'right',
				renderer : Ext.util.Format.numberRenderer('0.00'),
				width : 100
			}, {
				text : 'Gross',
				dataIndex : 'payAmount',
				align : 'right',
				renderer : Ext.util.Format.numberRenderer('0.00'),
				width : 110
			}, {
				text : 'Pen.Hrs.',
				dataIndex : 'pensionHours',
				align : 'right',
				renderer : Ext.util.Format.numberRenderer('0.00'),
				width : 100
			}, {
				text : 'Pen.Gross',
				dataIndex : 'pensionGross',
				reference : 'pensionGrossColumn',
				align : 'right',
				width : 100
			}, {
				text : 'Pen.Units',
				dataIndex : 'pensionUnits',
				reference : 'pensionUnitsColumn',
				align : 'right',
				width : 100
			}, {
				text : 'TK1',
				dataIndex : 'tk1Value',
				sortable : false,
				hidden : true,
				reference : 'tk1Column',
				width : 100
			}, {
				text : 'TK2',
				dataIndex : 'tk2Value',
				sortable : false,
				hidden : true,
				reference : 'tk2Column',
				width : 100
			}, {
				text : 'TK3',
				dataIndex : 'tk3Value',
				sortable : false,
				hidden : true,
				reference : 'tk3Column',
				width : 100
			}, {
				text : 'TK4',
				dataIndex : 'tk4Value',
				sortable : false,
				hidden : true,
				reference : 'tk4Column',
				width : 100
			}, {
				text : 'TK5',
				dataIndex : 'tk5Value',
				sortable : false,
				hidden : true,
				reference : 'tk5Column',
				width : 100
			}, {
				text : 'TK6',
				dataIndex : 'tk6Value',
				sortable : false,
				hidden : true,
				reference : 'tk6Column',
				width : 100
			}, {
				text : 'TK7',
				dataIndex : 'tk7Value',
				sortable : false,
				hidden : true,
				reference : 'tk7Column',
				width : 100
			}, {
				text : 'TK8',
				dataIndex : 'tk8Value',
				sortable : false,
				hidden : true,
				reference : 'tk8Column',
				width : 100
			}, {
				text : 'TK9',
				dataIndex : 'tk9Value',
				sortable : false,
				hidden : true,
				reference : 'tk9Column',
				width : 100
			}, {
				text : 'TK10',
				dataIndex : 'tk10Value',
				sortable : false,
				hidden : true,
				reference : 'tk10Column',
				width : 100
			}, {
				text : 'Expense Location',
				dataIndex : 'expenseLocation',
				sortable : false,
				hidden : true,
				width : 100
			}, {
				text : 'sickTimeHours',
				dataIndex : 'sickTimeHours',
				renderer : Ext.util.Format.numberRenderer('0.00'),
				sortable : false,
				hidden : true,
				width : 100
			}, {
				text : 'isOverrideSickTimeHours',
				dataIndex : 'isOverrideSickTimeHours',
				sortable : false,
				hidden : true,
				width : 100
			}, {
				text : 'isWorkedHours',
				dataIndex : 'isWorkedHours',
				sortable : false,
				hidden : true,
				reference: 'isWorkedHoursRef'
			}, {
				text : 'workedHoursTotal',
				dataIndex : 'workedHoursTotal',
				sortable : false,
				hidden : true,
				reference: 'workedHoursTotal'
			}],
			layout : 'fit',
			margin : '1 2 1 2',
			bbar : [{
				xtype : 'button',
				text : 'Clear',
				handler : 'onClearBtnClick'
			}, {
				xtype : 'button',
				reference : 'saveHourcardButton',
				text : 'Save HourCard',
				handler : 'onSaveHourCardBtnClick',
				scope: 'controller'
			}, {
				xtype : 'button',
				text : 'View Fringes',
				reference : 'viewFringeButton',
				// hidden : (sessionStorage.getItem("tc_forceNoFringeCalculation") == "1" ? false : true),
				handler : 'onViewFringesBtnClick'
			}, {
				xtype : 'button',
				text : 'Recalc Fringes',
				reference : 'recalculateFringeButton',
				// hidden : (sessionStorage.getItem("tc_forceNoFringeCalculation") == "1" ? false : true),
				handler : 'onRecalcFringesBtnClick'
			}, {
				xtype : 'button',
				text : 'View Deductions',
				reference : 'viewDeductionButton',
				handler : 'onViewDeductionsBtnClick'
			}, {
				xtype : 'button',
				text : 'Close',
				handler : 'onCloseBtnClick'
			}, {
				xtype : 'button',
				enableToggle : true,
				text : 'Enable Fringes',
				reference : 'enablefringeBtn',
				// hidden : (sessionStorage.getItem("tc_forceNoFringeCalculation") == "1" ? false : true),
				listeners : {
					toggle : 'onEnableFringesBtnClick'
				}

			},{
				xtype : 'button',
				reference : 'copyEntriesButton',
				text : 'Copy Entries',
				disabled : true,
				handler : 'onCopyEntrieBtnClick'
			}, {
				xtype : 'button',
				hidden : true,
				text : 'Revert',
				reference : 'revertButton',
				handler : 'revertTimecardType'
			},{
				xtype : 'button',
				reference : 'saveCCButton',
				text : 'Save CC',
				handler : 'onSaveCCBtnClick'
			}, {
				xtype : 'button',
				text : 'EOR-Emp',
				reference : 'eorEmpButton',
				handler : 'onEOREmpBtnClick',
				hidden : true
			}, {
				text : 'Match',
				handler : 'onMatchBtnClick',
				reference : 'tbMatchBtn'
			},{
				xtype : 'button',
				reference : 'taxOverrideButton',
				hidden : true,
				text : 'Tax Override',
				handler : 'onTaxOverrideBtnClick'
			}, '->',
			{
				xtype : 'label',
				reference : 'estGrossTextField',
				text : 'Est Gross: 0.00'
			}, {
				xtype : 'hiddenfield',
				reference : 'estimatedGrossField'	
			}, {
				xtype : 'button',
                iconCls: 'hourAddsmall',
                hidden : true,
                handler: 'onHourAddClicked',
                reference : 'grossAddButton'          
            }, {
				xtype: 'displayfield',
				fieldLabel: '',
				labelWidth:10,
				decimalPrecision: 2,
				hidden : true,
				forcePrecision : true,
				value : 0.0,
				reference: 'grossRoundValue',
				name:'roundedGross'
			}, {
				xtype : 'button',
                iconCls: 'hourSubsmall',
                hidden : true,
                handler: 'onHourSubtractClicked',
                reference : 'grossSubButton'
            }, {
				xtype : 'button',
				text : 'Totals',
				handler : 'onTotalsBtnClick'
			}, {
				xtype : 'label',
				reference : 'totalGrossField',
				text : 'Total Gross: 0.00'
			}, {
				xtype : 'hiddenfield',
				reference : 'totalGrossAmount'
			}, {
				xtype : 'hiddenfield',
				name : 'eorEmployeeId',
				reference : 'eorEmployeeIdField'
			}],
			listeners : {
				itemclick : 'onHourTimecardSelect'
			}
		}]
	}],

	listeners : {
		'beforeclose' : 'checkBeforeCloseHourcard',
		afterlayout : 'onHourCardRender'
	}

});