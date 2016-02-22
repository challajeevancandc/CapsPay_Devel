/**
 * Hour timecard view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.mainview.batch.timecards.hourtimecard.HourTimecard', {
					extend : 'Ext.panel.Panel',
					xtype : 'batch-hourtimecard',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.mainview.batch.timecards.hourtimecard.HourTimecardController',
							'CapsPay.view.mainview.batch.timecards.hourtimecard.HourTimecardModel',
							'CapsPay.view.common.CustomGrid' ,
							'CapsPay.view.common.ComboGrid',
							'Ext.PagingToolbar'],
					controller : 'batch-hourtimecard-viewctrl',
					viewModel : {
						type : 'batch-hourtimecard-viewmodel'
					},
					//plugins : 'viewport',
					layout : 'border',
					items : [
							{
								region : 'north', // position for region
								xtype : 'form',
								reference : 'employeePanel',
								height : 100,
								margin : '1 2 1 2',
								layout : 'vbox',
								tbar : [ {
						    		   columnWidth : 0.40,
						    		   xtype : 'container',
						    		  // margin : '5 0 0 10',
						    		   maxWidth : 400,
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
										items : [ {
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
											//width : 100,
											xtype : 'textfield',
											margin : '0 0 0 10',
											reference : 'txtSSN',
											width : '100%',
											maxWidth : 100,
											name : 'ssn',
											plugins: [new CapsPay.util.InputTextMask('999-99-9999')],
											listeners : {
												specialkey : 'onEnterKeyPressed'
											}
										},{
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
										},{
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
										} ]
									},
									{
										xtype : 'hiddenfield',
										margin : '0 0 0 10',
										reference : 'txtEorEmployeeId',
										width : '100%',
										maxWidth : 100,
										name : 'eorEmployeeId'
									}]
						    		  
						    	   }
								        
								        /*{
									xtype : 'combogrid',
									reference : 'eorEmployeeSearchList',
									fieldLabel : 'Eor Employee Search',
									emptyText : "Please enter SSN,Last Name,First Name",
									labelWidth : 130,
									width : 400,
									valueField : 'lastName',
									displayField : 'lastName',
									pageSize : 25,
									queryMode : 'remote',
									triggerAction : 'all',
									//store : Ext.create('Ext.data.Store'),
									//eorEmpolyeeSearchList1
								    listConfig: {
								    	height: 200,
										minWidth: 700,
										columns : [ {
											text : 'Last Name',
											dataIndex : 'lastName',
											minWidth : 150,
											flex : 1
										}, {
											text : 'First Name',
											dataIndex : 'firstName',
											flex : 1,
											minWidth : 150
										}, {
											text : 'SSN',
											dataIndex : 'ssn',
											flex : 1,
											minWidth : 150
										},  {
											text : 'Employee Type',
											dataIndex : 'employeeType',
											flex : 1,
											minWidth : 150
										},  {
											text : 'State',
											dataIndex : 'state',
											flex : 1,
											minWidth : 150
										},  {
											text : 'Phone',
											dataIndex : 'phone',
											flex : 1,
											minWidth : 150
										} , {
											text : 'Corporation',
											dataIndex : 'corporation',
											flex : 1,
											minWidth : 150
										}]
								      ,
										bind : {
											store : '{eorEmpolyeeSearchList1}'
										},
										listeners : {
											itemclick : 'onEmployeeSelect'
										},
										bbar: [{
									        xtype: 'pagingtoolbar',
									        bind : {
									        	store: '{eorEmpolyeeSearchList1}' // same store GridPanel is using
									        },
									       // dock: 'bottom',
									        displayInfo: true
									    }]
								       columns: [
								           {
								           header: 'Name',
								           dataIndex: 'name'
								           }
								       ],bbar : Ext.create('Ext.PagingToolbar', {
											store : Ext.create('Ext.data.Store'),
											displayInfo : true,
											displayMsg : 'Displaying {0} - {1} of {2}',
											emptyMsg : "No data to display"
										})
								    },
									reference : 'eorEmployeeSearchCombo'
								}*/,{
									xtype : 'label',
									style : 'font-weight : bold;',
									width : 400,
									labelStyle : 'font-weight : bold;',
//									text : 'Project: TEST  Batch: 199626',
									reference : 'projectInfoLbl'
								},'->',{
									xtype : 'label',
									style : 'font-weight : bold;',
									labelStyle : 'font-weight : bold;',
//									text : 'Last Computed By: kshahu  On: Tue Dec 15 16:24:51 GMT+530 2015',
									reference : 'computedByInfoLbl'
								}],
								items : [
								         /*{
											xtype : 'fieldcontainer',
											margin : '5 5 5 5',
											layout : {
												type : 'hbox'
											},
											items : [
													{
														xtype : 'label',
														style : 'font-weight : bold;',
														width : 400,
														labelStyle : 'font-weight : bold;',
														text : 'Project: TEST  Batch: 199626',
														reference : 'projectInfoLbl'
													},
													{
														xtype : 'label',
														style : 'font-weight : bold;',
														labelStyle : 'font-weight : bold;',
														text : 'Last Computed By: kshahu  On: Tue Dec 15 16:24:51 GMT+530 2015',
														reference : 'computedByInfoLbl'
													} ]
										},*/
										{
											xtype : 'fieldcontainer',
											margin : '5 5 5 5',
											layout : {
												type : 'hbox'
											},
											defaults : {
												labelAlign : 'top',
												labelStyle : 'font-weight : bold;',
												labelSeparator : ""
											},
											items : [
													{
														xtype : 'displayfield',
														fieldLabel : 'EID',
														width : 150,
														value : '606019656',
														name : 'ssn',
														reference : 'ssnField'
													},
													{
														xtype : 'displayfield',
														fieldLabel : 'Last Name',
														value : 'H',
														width : 150,
														name : 'lastName',
														reference : 'lastNameField'
													},
													{
														xtype : 'displayfield',
														fieldLabel : 'First Name',
														value : 'AUDRA',
														width : 150,
														name : 'firstName',
														reference : 'firstNameField'
													},
													{
														xtype : 'displayfield',
														fieldLabel : 'Employee Type',
														value : 'W2',
														width : 150,
														name : 'employeeType',
														reference : 'employeeTypeField'
													},
													{
														xtype : 'displayfield',
														fieldLabel : 'Address',
														width : 300,
														value : '7650 ISABEL DR COTATI CA 94931-4134',
														//hidden : true,
														name : 'fullAddress',
														reference : 'addressField'
													},
													,
													{
														xtype : 'displayfield',
														fieldLabel : 'Corporation Name',
														name : 'corporationName',
														// hidden : true,
														reference : 'corporationNameField'
													} ]
										} ]
							}, {
								region : 'south', // position for region
								xtype : 'form',
								height : 400,
								scrollable : true,
								bodyPadding : '10 10 0 10',
								reference : 'hourcardForm',
								split: true,
								collapsible : true,
								hideCollapseTool : true,
								header : false,
								margin : '1 2 1 2',
								tbar : [{
										text : 'First',
										handler : 'onFirstBtnClick'
									},{
										text : 'Prev',
										handler : 'onPrevBtnClick'
									},{
										text : 'Next',
										handler : 'onNextBtnClick'
									},{
										text : 'Last',
										handler : 'onLastBtnClick'
									},{
										text : 'New HourCard - Retain entries',
										reference : 'retainHourcardButton',
										handler : 'onHourCardRetainBtnClick'
									},{
										text : 'New HourCard - Remove entries',
										reference : 'removeHourcardButton',
										handler : 'onHourCardRemoveBtnClick'
									}],
									
									items : [{
										xtype : 'form',
										layout : 'vbox',
										defaults : {
											style : 'margin-left : 5px;'
										},
										items :[{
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
												items : [
												  //hiddenfield is used to save or update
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
												//End
												{
													xtype : 'datefield',
													fieldLabel :'Start of Week',
													hidden : true,
													width : 205,
													format : 'm/d/Y',
													reference : 'startOfWeekField',
													name : 'startOfWeek'
												},{
													xtype : 'datefield',
													fieldLabel :'Work Start Date',
													width : 205,
													format : 'm/d/Y',
													submitFormat : 'D m/d/Y',
													allowBlank : false,
													reference : 'workStartDateField',
													name : 'workStartDate',
													/*itemId: 'workStartDateField',
											        vtype: 'daterange',
											        endDateField: 'workEndDateField', */
													listeners : {
														blur : 'onBlur',
														focus : 'onFocus'
													}
												},{
													xtype : 'datefield',
													fieldLabel :'Work End Date',
													width : 205,
													margin : '0 0 0 10',
													format : 'm/d/Y',
													submitFormat : 'D m/d/Y',
													allowBlank : false,
													reference : 'workEndDateField',
													name : 'workEndDate'
													/*	,
													itemId: 'workEndDateField',
											        vtype: 'daterange',
											        startDateField: 'workStartDateField' */
												}]
											},{
												xtype : 'combo',
												selectOnFocus : true,
												valueField : 'locationId',
												displayField : 'locationCode',
												queryMode : 'local',
												margin : '0 0 0 10',
												//labelWidth : 90,
												forceSelection : true,
												allowBlank : false,
												fieldLabel : 'Work Location',
												reference : 'workLocationCombo',
												name : 'locationId',
												bind : {
													store : '{workLocationComboList}'
												}
											},{
												xtype : 'checkbox',
												margin : '0 0 0 10',
												width : 200,
												fieldLabel :'Sick Time Accrual',
												inputValue : 1,
												uncheckedValue : 0,
												reference : 'sickTimeAccrualCheckBox',
												name : 'isSickTimeAccrual',
												listeners : {
													change : 'onSickTimeAccrualChange'
												}
											}]
										},{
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
													fieldLabel :'Contract',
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
													}
												]
											},{
												xtype : 'combo',
												margin : '0 0 0 10',
												//labelWidth : 90,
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
											},{
												xtype : 'combo',
												margin : '0 0 0 10',
												width : 250,
												fieldLabel :'Schedule',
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
											}]
										},{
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
													fieldLabel :'Job Title',
													width : 420,
													selectOnFocus : true,
													allowBlank : false,
													forceSelection : true,
													reference : 'jobTitleCombo',
													bind : {
														store : '{jobTitleComboList}'
													},
													listConfig : {
														minWidth : 300
													},
													valueField : 'contractUnionScheduleOccupationId',
													displayField : 'description',
													tpl: Ext.create('Ext.XTemplate',
											                  '<tpl for=".">',
											                   '<div class="x-boundlist-item">',
											                     '{occupationCode} - {description}',
											                   '</div>',
											                  '</tpl>'
													),
													queryMode : 'local',
													name : 'contractUnionScheduleOccupationId',
													listeners : {
														select : 'onJobTitleSelect'
													}
													}]
											}, {
												xtype : 'checkbox',
												margin : '0 0 0 10',
												width : 120,
												//labelWidth : 90,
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
												fieldLabel : 'CWFT Exempt',
												inputValue : 1,
												uncheckedValue : 0,
												reference : 'isCwftExemptCheckBox',
												name : 'isCwftExempt'
											}, {
												xtype : 'checkbox',
												margin : '0 0 0 10',
												width : 275,
												labelWidth : 145,
												fieldLabel :'Override Sick Time Hours',
												inputValue : 1,
												uncheckedValue : 0,
												name : 'isOverrideSickTimeHours',
												reference : 'overrideSickTimeHours',
												listeners : {
													change : 'onOverrideSickTimeHoursChange'
												}
											}]
										},{
											xtype : 'fieldcontainer',
											layout : 'hbox',
											defaults : {
												labelSeparator : ''
											},
											items : [{
												xtype : 'customnumberfield',
												fieldLabel :'Calc. Rate',
												width : 205,
												maxValue : 999999999,
												decimalPrecision : 4 ,
												name : 'payRate',
												reference : 'calculateRateField',
												listeners : {
													change : 'calculateAmount'
												}
											},{
												xtype : 'customnumberfield',
												fieldLabel :'Pay Units',	
												width : 205,
												margin : '0 0 0 10',
												decimalPrecision : 4 ,
												reference : 'payUnitsField',
												name : 'payUnits',
												listeners : {
													change : 'calculateAmount'
												}
											},{
												xtype : 'fieldcontainer',
												layout : 'hbox',
												width : 250,
												margin : '0 0 0 10',
												defaults : {
													labelSeparator : ''
												},
												items : [{
													xtype : 'textfield',
													fieldLabel :'Pay Type',
													//labelWidth : 90,
													width : 205,
													reference : 'payTypeTxtField',
													name : 'payType',
													listeners : {
														specialkey : 'getPayTypeDetailByPayType',
														change : 'onPayTypeValueChange'
													}
												},{
													xtype : 'hiddenfield',
													fieldLabel :'Pay Type Id',
													reference : 'payTypeIdTxtField',
													name : 'payTypeId'
												}, {
													xtype : 'button',
													iconCls : 'magnifier-icon',
													tooltip : 'Find PayType',
													listeners : {
														click : 'onFindPayTypeBtnClick'
													}
												}/*, {
													xtype : 'hiddenfield',
													fieldLabel :'revMask',
													reference : 'revMask',
													name : 'revMask'
												}, {
													xtype : 'hiddenfield',
													fieldLabel :'revMaskCorp',
													reference : 'revMaskCorp',
													name : 'revMaskCorp'
												}, {
													xtype : 'hiddenfield',
													fieldLabel :'expMask',
													reference : 'expMask',
													name : 'expMask'
												}, {
													xtype : 'hiddenfield',
													fieldLabel :'expMaskCorp',
													reference : 'expMaskCorp',
													name : 'expMaskCorp'
												}, {
													xtype : 'hiddenfield',
													fieldLabel :'isCommissionable',
													reference : 'isCommissionable',
													name : 'isCommissionable'
												}, {
													xtype : 'hiddenfield',
													fieldLabel :'isFeesable',
													reference : 'isFeesable',
													name : 'isFeesable'
												}, {
													xtype : 'hiddenfield',
													fieldLabel :'isMisc',
													reference : 'isMisc',
													name : 'isMisc'
												}, {
													xtype : 'hiddenfield',
													fieldLabel :'isSession',
													reference : 'isSession',
													name : 'isSession'
												}, {
													xtype : 'hiddenfield',
													fieldLabel :'isSupplementalPay',
													reference : 'isSupplementalPay',
													name : 'isSupplementalPay'
												}, {
													xtype : 'hiddenfield',
													fieldLabel :'isMisc',
													reference : 'isMisc',
													name : 'isMisc'
												}, {
													xtype : 'hiddenfield',
													fieldLabel :'isCompable',
													reference : 'isCompable',
													name : 'isCompable'
												}*/]
											},{
												xtype : 'displayfield',
												margin : '0 0 0 10',
												width : 300,
												submitValue : false,
												reference : 'payTypeDescription',
												name : 'payTypeDescription'
											}
											
											/*{
												xtype : 'customnumberfield',
												margin : '0 0 0 10',
												width : 150,
												labelWidth : 70,
												fieldLabel : 'Pay Amount'
											},{
												xtype : 'checkbox',
												width : 120,
												margin : '0 0 0 10',
												fieldLabel :'Override Amount'
											},{
												xtype : 'customnumberfield',
												margin : '0 0 0 10',
												width : 130,
												labelWidth : 100,
												fieldLabel : 'Pension Hours'
											},{
												xtype : 'customnumberfield',
												margin : '0 0 0 10',
												width : 150,
												labelWidth : 100,
												fieldLabel : 'Sick Time Hours'
											}*/
											]
										},{
											xtype : 'fieldcontainer',
											layout : 'hbox',
											defaults : {
												labelSeparator : ''
											},
											items : [{
												xtype : 'customnumberfield',
												width : 205,
												fieldLabel : 'Scale',
												name : 'scale',
												readOnly : true,
												decimalPrecision : 4 ,
												reference : 'scaleField',
												listeners : {
													specialkey : 'onScaleEnter',
													change : 'calculateAmount'
												}
											},{
												xtype : 'customnumberfield',
												width : 205,
												fieldLabel : 'Pay Amount',
												name : 'payAmount',
												margin : '0 0 0 10',
												reference : 'payAmountField',
												listeners : {
													change : 'calculateAmount'
												}
											},{
												xtype : 'checkbox',
												width : 115,
												margin : '0 0 0 10',
												fieldLabel :'Override Amount',
												name : 'isOverridePayAmount',
												reference : 'overrideAmountCheckBox',
												inputValue : 1,
												uncheckedValue : 0,
												listeners : {
													change : 'onOverrideAmountChange'
												}
											},{
												xtype : 'customnumberfield',
												margin : '0 0 0 10',
												width : 150,
												labelWidth : 90,
												fieldLabel : 'Pension Hours',
												reference : 'pensionHoursField',
												name : 'pensionHours'
											},{
												xtype : 'customnumberfield',
												margin : '0 0 0 10',
												width : 150,
												labelWidth : 100,
												fieldLabel : 'Sick Time Hours',
												reference : 'sickTimeHoursField',
												name : 'sickTimeHours'
											},{
												xtype : 'customtextfield',
												margin : '0 0 0 10',
												width : 250,
												labelWidth : 100,
												fieldLabel : 'Expense Location',
												maxLength : 50,
												reference : 'expenseLocationField',
												name : 'expenseLocation'
											}]
										},{
											xtype : 'form',
											layout : 'hbox',
											items : [{
												xtype : 'fieldset',
												reference : 'trackingKeysFieldSet',
												width : 500,
												title : 'Tracking keys',
												layout : 'vbox',
												items : [{
													xtype : 'fieldcontainer',
													layout : 'hbox',
													defaults : {
														labelSeparator : '',
														labelAlign : 'top',
														margin : '0 5 0 0',
														style : 'border-color:red',
														width : 80
													},
													items : [{
														xtype : 'textfield',
														fieldLabel : 'TK1',
														reference : 'tk1Name',
														name : 'tk1Value'
													},{
														xtype : 'textfield',
														fieldLabel : 'TK2',
														reference : 'tk2Name',
														name : 'tk2Value'
													},{
														xtype : 'textfield',
														fieldLabel : 'TK3',
														reference : 'tk3Name',
														name : 'tk3Value'
													},{
														xtype : 'textfield',
														fieldLabel : 'TK4',
														reference : 'tk4Name',
														name : 'tk4Value'
													},{
														xtype : 'textfield',
														fieldLabel : 'TK5',
														reference : 'tk5Name',
														name : 'tk5Value'
													}]
												},{
													xtype : 'fieldcontainer',
													layout : 'hbox',
													defaults : {
														labelSeparator : '',
														labelAlign : 'top',
														margin : '0 5 0 0',
														style : 'border-color:red',
														width : 80
													},
													items : [{
														xtype : 'textfield',
														fieldLabel : 'TK6',
														reference : 'tk6Name',
														name : 'tk6Value'
													},{
														xtype : 'textfield',
														fieldLabel : 'TK7',
														reference : 'tk7Name',
														name : 'tk7Value'
													},{
														xtype : 'textfield',
														fieldLabel : 'TK8',
														reference : 'tk8Name',
														name : 'tk8Value'
													},{
														xtype : 'textfield',
														fieldLabel : 'TK9',
														reference : 'tk9Name',
														name : 'tk9Value'
													},{
														xtype : 'textfield',
														fieldLabel : 'TK10',
														reference : 'tk10Name',
														name : 'tk10Value'
													}]
												}]
											},{
												xtype : 'fieldset',
												width : 400,
												margin : '0 0 0 10',
												title : 'Additional fields',
												collapsible : true,
												collapsed : true,
												layout : 'column',
												items : [{
													columnWidth : 0.50,
													defaults : {
														labelSeparator : '',
														labelAlign : 'top'
													},
													layout : 'vbox',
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
													},{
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
														valueField : 'workZoneId',
														displayField : 'workZone',
														tpl: Ext.create('Ext.XTemplate',
												                  '<tpl for=".">',
												                   '<div class="x-boundlist-item">',
												                     '{workZone} - {workZoneDescription}',
												                   '</div>',
												                  '</tpl>'
														),
														queryMode : 'local',
														name : 'workZoneId'
													},{
														xtype : 'checkbox',
														fieldLabel : 'On Production',
														inputValue : 1,
														name : 'isProduction',
														uncheckedValue : 0
													}]
												},{
													columnWidth : 0.50,
													defaults : {
														labelSeparator : '',
														labelAlign : 'top'
													},
													layout : 'vbox',
													items : [{
														xtype : 'textfield',
														fieldLabel : 'Voucher #',
														maxLength : 15,
														name : 'voucherNumber'
													},{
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
														valueField : 'workStatusId',
														displayField : 'workStatus',
														tpl: Ext.create('Ext.XTemplate',
												                  '<tpl for=".">',
												                   '<div class="x-boundlist-item">',
												                     '{workStatus} - {workStatusDescription}',
												                   '</div>',
												                  '</tpl>'
														),
														queryMode : 'local',
														name : 'workStatusId'
													},{
														xtype : 'numberfield',
														minValue : 0, //prevents negative numbers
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
											}]
										},{
											xtype : 'panel',
											margin : '5 0 5 0',
											//flex : 1,
											width : '100%',
											buttonAlign : 'center',
											buttons : [{
												xtype : 'button',
												margin : '0 0 0 5',
												text : 'Save As New',
												reference : 'saveAsNewButton',
												handler : 'onSaveAsNewBtnClick'
											},{
												xtype : 'button',
												margin : '0 0 0 5',
												text : 'Update',
												reference : 'updateButton',
												handler : 'onUpdateBtnClick'
											},{
												xtype : 'button',
												margin : '0 0 0 5',
												text : 'Delete',
												reference : 'deleteButton',
												handler : 'onDeleteBtnClick'
											}]
										}]
									}]
							},{
								region : 'center', // center region is required, no width/height specified
								xtype : 'grid',
								scrollable : true,
								bind : {
									store : '{hourTimecardList}'
								},
								reference : 'hourcardGrid',
								columns : [{
									text : 'Work Start Date',
									dataIndex : 'workStartDate',
									width : 125,
									renderer : function(value, cellMetadata, record) {
														/*if(value==null) return null;
														var val;
														if(record.get("isFringe")){
															val = "<span class=\"bw-TextField-Disabled\">"+value+"</span>";
														}
														else if(!record.get("isFringe")){
															val = "<span class=\"bw-TextField-Disabled\">"+value+"</span>";
														}
														else
															val = value.toString();
														return val;*/
										if(value != null)
										return Ext.util.Format.date(value, 'D m/d/Y');
									}
								},
								{
									text : 'Work End Date',
									dataIndex : 'workEndDate',
									width : 125,
									renderer : function(value, cellMetadata, record) {
														/*if(value==null) return null;
														var val;
														if(record.get("isFringe") ){
															val = "<span class=\"bw-TextField-Disabled\">"+value+"</span>";
														}
														else if(!record.get("isFringe")){
															val = "<span class=\"bw-TextField-Disabled\">"+value+"</span>";
														}
														else
															val = value.toString();
														return val;*/
										if(value != null)
											return Ext.util.Format.date(value, 'D m/d/Y');
									}
								},
								{
									text : 'Work Location',
									dataIndex : 'workState',
									width : 125
								},
								{
									text : 'Union Local',
									dataIndex : 'unionId',
									width : 125
								},
								{
									text : 'Job Title',
									dataIndex : 'occupationDescription',
									flex : 1,
									minWidth : 200
								},
								{
									text : 'Pay Type',
									dataIndex : 'payTypeCode',
									width : 140
								},
								{
									text : 'CPJN',
									dataIndex : 'productionJobNumberDescription',
									align : 'center',
									width : 125
								},
								{
									text : 'Scale',
									dataIndex : 'scale',
									align : 'right',
									renderer : Ext.util.Format.numberRenderer('0.000'),
									width : 100
								},
								{
									text : 'Rate',
									dataIndex : 'payRate',
									align : 'right',
									renderer : Ext.util.Format.numberRenderer('0.000000'),
									width : 100
								},
								{
									text : 'Units',
									dataIndex : 'payUnits',
									align : 'right',
									renderer : Ext.util.Format.numberRenderer('0.00'),
									width : 100
								},
								{
									text : 'Gross',
									dataIndex : 'payAmount',
									align : 'right',
									renderer : Ext.util.Format.numberRenderer('0.00'),
									width : 150
								},
								{
									text : 'Pen.Hrs.',
									dataIndex : 'pensionHours',
									align : 'right',
									renderer : Ext.util.Format.numberRenderer('0.00'),
									width : 100
								},
								{
									text : 'TK1',
									dataIndex : 'tk1Value',
									sortable : false,
									//hidden : true,
									reference : 'tk1Column',
									width : 100
								},
								{
									text : 'TK2',
									dataIndex : 'tk2Value',
									sortable : false,
									//hidden : true,
									reference : 'tk2Column',
									width : 100
								},
								{
									text : 'TK3',
									dataIndex : 'tk3Value',
									sortable : false,
									//hidden : true,
									reference : 'tk3Column',
									width : 100
								},
								{
									text : 'TK4',
									dataIndex : 'tk4Value',
									sortable : false,
									//hidden : true,
									reference : 'tk4Column',
									width : 100
								},
								{
									text : 'TK5',
									dataIndex : 'tk5Value',
									sortable : false,
									//hidden : true,
									reference : 'tk5Column',
									width : 100
								},
								{
									text : 'TK6',
									dataIndex : 'tk6Value',
									sortable : false,
									//hidden : true,
									reference : 'tk6Column',
									width : 100
								},
								{
									text : 'TK7',
									dataIndex : 'tk7Value',
									sortable : false,
									//hidden : true,
									reference : 'tk7Column',
									width : 100
								},
								{
									text : 'TK8',
									dataIndex : 'tk8Value',
									sortable : false,
									//hidden : true,
									reference : 'tk8Column',
									width : 100
								},
								{
									text : 'TK9',
									dataIndex : 'tk9Value',
									sortable : false,
									//hidden : true,
									reference : 'tk9Column',
									width : 100
								},
								{
									text : 'TK10',
									dataIndex : 'tk10Value',
									sortable : false,
									//hidden : true,
									reference : 'tk10Column',
									width : 100
								},
								{
									text : 'Expense Location',
									dataIndex : 'expenseLocation',
									sortable : false,
									hidden : true,
									width : 100
								},
								{
									text : 'sickTimeHours',
									dataIndex : 'sickTimeHours',
									renderer : Ext.util.Format.numberRenderer('0.00'),
									sortable : false,
									hidden : true,
									width : 100
								},
								{
									text : 'isOverrideSickTimeHours',
									dataIndex : 'isOverrideSickTimeHours',
									sortable : false,
									hidden : true,
									width : 100
								}
								],
								layout : 'fit',
								margin : '1 2 1 2',
								bbar : [
								{
									xtype : 'button',
									text : 'Clear',
									handler : 'onClearBtnClick'
								},
								{
									xtype : 'button',
									reference : 'saveHourcardButton',
									text : 'Save HourCard',
									handler : 'onSaveHourCardBtnClick'
								},
								{
									xtype : 'button',
									text : 'View Fringes',
									reference : 'viewFringeButton',
									//hidden : (sessionStorage.getItem("tc_forceNoFringeCalculation") == "1" ? false : true),
									handler : 'onViewFringesBtnClick'
								},
								{
									xtype : 'button',
									text : 'Recalc Fringes',
									reference : 'recalculateFringeButton',
									//hidden : (sessionStorage.getItem("tc_forceNoFringeCalculation") == "1" ? false : true),
									handler : 'onRecalcFringesBtnClick'
								},
								{
									xtype : 'button',
									text : 'View Deductions',
									reference : 'viewDeductionButton',
									handler : 'onViewDeductionsBtnClick'
								},
								{
									xtype : 'button',
									text : 'Close',
									handler : 'onCloseBtnClick'
								},
								{
									xtype : 'button',
									enableToggle : true,
									text : 'Enable Fringes',
									//hidden : (sessionStorage.getItem("tc_forceNoFringeCalculation") == "1" ? false : true),
									listeners : {
										toggle : 'onEnableFringesBtnClick'
									}
									
								},
								{
									xtype : 'button',
									hidden : true,
									text : 'Revert',
									reference : 'revertButton',
									handler : 'revertTimecardType'
									
								},
								'->',
								{
									xtype : 'button',
									text : 'Totals',
									handler : 'onTotalsBtnClick'
								},
								{
									xtype : 'label',
									reference : 'totalGrossField',
									text : 'Total Gross: 0.00'
								}
								],
								listeners : {
									itemclick : 'onHourTimecardSelect'
								}
							} ]
				});
