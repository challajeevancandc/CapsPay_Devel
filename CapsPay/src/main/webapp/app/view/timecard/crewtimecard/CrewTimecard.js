/**
 * crew timecard view
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.timecard.crewtimecard.CrewTimecard', {
					extend : 'Ext.panel.Panel',
					xtype : 'crewtimecard',
					requires : [
							'Ext.container.Container',
							'CapsPay.view.timecard.crewtimecard.CrewTimecardController',
							'CapsPay.view.timecard.crewtimecard.CrewTimecardModel',
							'CapsPay.view.common.CustomGrid' ,
							'CapsPay.view.common.ComboGrid',
							'Ext.PagingToolbar'],
					controller : 'crewtimecard-viewctrl',
					viewModel : {
						type : 'crewtimecard-viewmodel'
					},
					scrollable : true,
					layout : {
						type : 'vbox',
						align : 'stretch'
					},
					items : [
							{
								//region : 'north', 
								xtype : 'form',
								reference : 'timecardHeaderPanel',
								height : 270,
								margin : '1 2 1 2',
								layout : 'vbox',
								tbar : [{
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
								    },
									reference : 'eorEmployeeSearchCombo'
								},{
									xtype : 'label',
									style : 'font-weight : bold;',
									width : 400,
									labelStyle : 'font-weight : bold;',
									text : 'Project: TEST  Batch: 199626',
									reference : 'projectInfoLbl'
								},'->',{
									xtype : 'label',
									style : 'font-weight : bold;',
									labelStyle : 'font-weight : bold;',
									text : 'Last Computed By: kshahu  On: Tue Dec 15 16:24:51 GMT+530 2015',
									reference : 'computedByInfoLbl'
								}],
								items : [
										{
											xtype : 'fieldcontainer',
											//margin : '5 5 5 5',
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
														margin : '0 0 0 5',
														fieldLabel : 'EID',
														width : 150,
														value : '606019656',
														name : 'ssn',
														labelClsExtra : 'timecardCls',
														reference : 'ssnField'
													},
													{
														xtype : 'displayfield',
														fieldLabel : 'Last Name',
														value : 'H',
														width : 150,
														name : 'lastName',
														labelClsExtra : 'timecardCls',
														reference : 'lastNameField'
													},
													{
														xtype : 'displayfield',
														fieldLabel : 'First Name',
														value : 'AUDRA',
														width : 150,
														name : 'firstName',
														labelClsExtra : 'timecardCls',
														reference : 'firstNameField'
													},
													{
														xtype : 'displayfield',
														fieldLabel : 'Employee Type',
														value : 'W2',
														width : 150,
														name : 'employeeType',
														labelClsExtra : 'timecardCls',
														reference : 'employeeTypeField'
													},
													{
														xtype : 'displayfield',
														fieldLabel : 'Address',
														width : 300,
														value : '7650 ISABEL DR COTATI CA 94931-4134',
														//hidden : true,
														name : 'fullAddress',
														labelClsExtra : 'timecardCls',
														reference : 'addressField'
													},
													,
													{
														xtype : 'displayfield',
														fieldLabel : 'Corporation Name',
														name : 'corporationName',
														labelClsExtra : 'timecardCls',
														// hidden : true,
														reference : 'corporationNameField'
													} ]
										}, {
											xtype : 'fieldcontainer',
											//margin : '5 5 5 5',
											layout : {
												type : 'hbox'
											},
											defaults : {
												labelAlign : 'top',
												labelStyle : 'font-weight : bold;',
												labelSeparator : ""
											},
											items : [ {
															xtype : 'datefield',
															fieldLabel : 'Start of Week',
															margin : '0 0 0 5',
															width : 100,
															format : 'm/d/Y',
															name : 'startofWeek',
															qtip: "Date of the start of the week.",
															tooltip : 'Date of the start of the week.',
															labelClsExtra : 'timecardCls',
															reference : 'startofWeekField'
														},
														{
															xtype : 'combo',
															selectOnFocus : true,
															valueField : 'locationId',
															displayField : 'locationCode',
															queryMode : 'local',
															margin : '0 0 0 5',
															//labelWidth : 90,
															forceSelection : true,
															allowBlank : false,
															fieldLabel : 'Work Location',
															reference : 'workLocationCombo',
															name : 'locationId',
															labelClsExtra : 'timecardCls',
															bind : {
																store : '{workLocationComboList}'
															}
														},
														 {
															xtype : 'checkbox',
															margin : '0 0 0 5',
															width : 100,
															labelWidth : 80,
															fieldLabel : 'CWFT Exempt',
															inputValue : 1,
															uncheckedValue : 0,
															reference : 'isCwftExemptCheckBox',
															labelClsExtra : 'timecardCls',
															name : 'isCwftExempt'
														},
														{
															xtype : 'checkbox',
															margin : '0 0 0 5',
															width : 200,
															fieldLabel :'Sick Time Accrual',
															inputValue : 1,
															uncheckedValue : 0,
															reference : 'sickTimeAccrualCheckBox',
															name : 'isSickTimeAccrual',
															labelClsExtra : 'timecardCls',
															listeners : {
																change : 'onSickTimeAccrualChange'
															}
														} ]
										}, {
											xtype : 'fieldcontainer',
											//margin : '5 5 5 5',
											layout : {
												type : 'hbox'
											},
											defaults : {
												labelAlign : 'top',
												labelStyle : 'font-weight : bold;',
												labelSeparator : ""
											},
											items : [{
															xtype : 'combo',
															margin : '0 0 0 5',
															//margin : '0 0 0 5',
															//labelWidth : 90,
															fieldLabel : 'Union Local',
															selectOnFocus : true,
															allowBlank : false,
															forceSelection : true,
															labelClsExtra : 'timecardCls',
															bind : {
																store : '{unionLocalComboList}'
															},
															listConfig : {
																minWidth : 300
															},
															valueField : 'contractUnionId',
															displayField : 'unionId',
															queryMode : 'local',
															name : 'contractUnionId',
															reference : 'unionLocalCombo',
															labelClsExtra : 'timecardCls',
															listeners : {
																select : 'onUnionLocalSelect'
															}
														},
														{
															xtype : 'combo',
															margin : '0 0 0 5',
															fieldLabel :'Job Title',
															width : 400,
															selectOnFocus : true,
															allowBlank : false,
															forceSelection : true,
															labelClsExtra : 'timecardCls',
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
														},
														{
															xtype : 'combo',
															selectOnFocus : true,
															labelClsExtra : 'timecardCls',
															valueField : 'type',
															displayField : 'type',
															queryMode : 'local',
															margin : '0 0 0 5',
															//hidden : Helper.isInternalUser(),
															//labelWidth : 90,
															forceSelection : true,
															allowBlank : false,
															fieldLabel : 'Tax Frequency',
															reference : 'taxFrequencyCombo',
															name : 'type',
															bind : {
																store : '{taxFrequencyComboList}'
															}
														},
														{
															xtype : 'combo',
															margin : '0 0 0 5',
															fieldLabel : 'Client/Production Job Number',
															labelClsExtra : 'timecardCls',
															selectOnFocus : true,
															reference : 'clientProdJobNumberCombo',
															bind : {
																store : '{clientProductionJobNumberComboList}'
															},
															listConfig : {
																minWidth : 300
															},
															valueField : 'clientProductionJobNumberId',
															displayField : 'productionJobNumber',
															tpl: Ext.create('Ext.XTemplate',
													                  '<tpl for=".">',
													                   '<div class="x-boundlist-item">',
													                     '{productionJobNumber} - {description}',
													                   '</div>',
													                  '</tpl>'
															),
															queryMode : 'local',
															name : 'clientProductionJobNumberId'
														} ]
										}, {
											xtype : 'fieldcontainer',
											margin : '5 5 5 5',
											layout : {
												type : 'hbox'
											},
											defaults : {
												labelAlign : 'top',
												labelStyle : 'font-weight : bold;',
												labelClsExtra : 'timecardCls',
												margin : '0 0 0 5',
												labelSeparator : ""
											},
											items : [{
															xtype : 'displayfield',
															labelClsExtra : 'timecardCls',
															margin : '0 10 0 0',
															fieldLabel : 'Studio',
															labelStyle : 'visibility : hidden;',
															value : 'Studio'
													}, {
															xtype : 'customnumberfield',
															fieldLabel :'Neg. Rate',
															width : 80,
															maxValue : 999999999,
															decimalPrecision : 4 ,
															maxLength : 14,
															name : 'negotiateRate',
															reference : 'negotiatedRateField'
													}, {
															xtype : 'combo',
															width : 70,
															fieldLabel : 'Rate Unit',
															selectOnFocus : true,
															allowBlank : false,
															forceSelection : true,
															bind : {
																store : '{rateUnitComboList}'
															},
															valueField : 'rateUnit',
															displayField : 'description',
															queryMode : 'local',
															name : 'rateUnit',
															reference : 'rateUnitCombo'
														},
														{
															xtype : 'customnumberfield',
															fieldLabel :'Guar. Hours',
															maxLength : 5,
															maxValue : 99,
															width : 80,
															decimalPrecision : 4 ,
															name : 'guaranteedHours',
															reference : 'GuaranteedHoursField'
														},
														{
															xtype : 'customnumberfield',
															fieldLabel :'Hourly Rate',
															maxLength : 11,
															maxValue : 10000,
															width : 80,
															decimalPrecision : 4 ,
															name : 'hourlyRate',
															reference : 'hourlyRateField'
														},
														{
															xtype : 'checkbox',
															width : 115,
															fieldLabel :'Pay Premium OT',
															name : 'isPayPremiumOT',
															reference : 'payPremiumOTCheckBox',
															inputValue : 1,
															uncheckedValue : 0
														},{
															xtype : 'customnumberfield',
															fieldLabel :'Scale OT Rate',
															maxLength : 9,
															maxValue : 100000,
															width : 100,
															decimalPrecision : 2 ,
															name : 'scaleOTRate',
															reference : 'scaleOTRateField'
														},{
															
															xtype : 'numberfield',
															minValue : 0, //prevents negative numbers
														    // Remove spinner buttons, and arrow key and mouse wheel listeners
														    hideTrigger : true,
														    keyNavEnabled : false,
														    mouseWheelEnabled : false,
															fieldLabel :'Guar. Days',
															maxLength : 5,
															maxValue : 7,
															width : 80,
															decimalPrecision : 0 ,
															name : 'guaranteedDays',
															reference : 'guaranteedDaysField'
														},{
															xtype : 'checkbox',
															width : 150,
															fieldLabel :'Allow Partial Work Week',
															name : 'isAllowPartialWorkWeek',
															inputValue : 1,
															uncheckedValue : 0
														},
														{
															xtype : 'combo',
															width : 100,
															selectOnFocus : true,
															valueField : 'hireLocationId',
															displayField : 'hireLocation',
															queryMode : 'local',
															//labelWidth : 90,
															forceSelection : true,
															allowBlank : false,
															fieldLabel : 'Hire Location',
															reference : 'hireLocationCombo',
															name : 'hireLocationId',
															bind : {
																store : '{hireLocationComboList}'
															}
														},
														{
															xtype : 'numberfield',
														    minValue : 0, //prevents negative numbers
														    // Remove spinner buttons, and arrow key and mouse wheel listeners
														    hideTrigger : true,
														    keyNavEnabled : false,
														    mouseWheelEnabled : false,
															fieldLabel :'Day Override',
															maxLength : 1,
															maxValue : 7,
															width : 85,
															decimalPrecision : 0 ,
															name : 'dayOverride',
															reference : 'dayOverrideField'
														} ]
										},
										
										/*{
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
											items : [{
														xtype : 'displayfield',
														margin : '0 0 0 5',
														fieldLabel : 'Distant'
													},{
														xtype : 'displayfield',
														margin : '0 0 0 5',
														fieldLabel : 'Neg. Rate'
													},{
														xtype : 'displayfield',
														margin : '0 0 0 5',
														fieldLabel : 'Guar. Hours'
													},{
														xtype : 'displayfield',
														margin : '0 0 0 5',
														fieldLabel : 'Hourly Rate'
													},{
														xtype : 'displayfield',
														margin : '0 0 0 5',
														fieldLabel : 'Scale OT Rate'
													},{
														xtype : 'displayfield',
														margin : '0 0 0 5',
														fieldLabel : 'Day Override'
													}]
										}, */
										
										{
											xtype : 'fieldcontainer',
											//margin : '5 5 5 5',
											layout : {
												type : 'hbox'
											},
											defaults : {
												xtype : 'textfield',
												labelAlign : 'top',
												labelStyle : 'font-weight : bold;',
												labelSeparator : "",
												labelClsExtra : 'timecardCls',
												margin : '0 0 0 5',
												style : 'border-color:red',
												width : 80
											},
											items : [{
												fieldLabel : 'TK1',
												reference : 'tk1Name',
												name : 'tk1Value'
											},{
												fieldLabel : 'TK2',
												reference : 'tk2Name',
												name : 'tk2Value'
											},{
												fieldLabel : 'TK3',
												reference : 'tk3Name',
												name : 'tk3Value'
											},{
												fieldLabel : 'TK4',
												reference : 'tk4Name',
												name : 'tk4Value'
											},{
												fieldLabel : 'TK5',
												reference : 'tk5Name',
												name : 'tk5Value'
											},{
												fieldLabel : 'TK6',
												reference : 'tk6Name',
												name : 'tk6Value'
											},{
												fieldLabel : 'TK7',
												reference : 'tk7Name',
												name : 'tk7Value'
											},{
												fieldLabel : 'TK8',
												reference : 'tk8Name',
												name : 'tk8Value'
											},{
												fieldLabel : 'TK9',
												reference : 'tk9Name',
												name : 'tk9Value'
											},{
												fieldLabel : 'TK10',
												reference : 'tk10Name',
												name : 'tk10Value'
											}]
										}
										]
							},
							
							{
								//region : 'center', // center region is required, no width/height specified
								xtype : 'grid',
								scrollable : true,
								bind : {
									store : '{timecardDayList}'
								},
								height : 450,
								//flex : 1,
								reference : 'crewTimecardGrid',
								columns : [{
									text : 'Work Start Date',
									dataIndex : 'workStartDate',
									width : 125
								},
								{
									text : 'Work End Date',
									dataIndex : 'workEndDate',
									width : 125
								},
								{
									text : 'Work Location',
									dataIndex : 'workLocation',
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
									dataIndex : 'productionJobNumber',
									align : 'center',
									width : 125
								},
								{
									text : 'Scale',
									dataIndex : 'scale',
									align : 'right',
									renderer : Ext.util.Format.numberRenderer('0.00'),
									width : 100
								},
								{
									text : 'Rate',
									dataIndex : 'payRate',
									align : 'right',
									renderer : Ext.util.Format.numberRenderer('0.0000'),
									width : 100
								},
								{
									text : 'Units',
									dataIndex : 'payUnits',
									align : 'right',
									renderer : Ext.util.Format.numberRenderer('0.0000'),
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
							    dockedItems: [{
							        xtype: 'toolbar',
							        enableOverflow : true,
							        dock: 'top',
							        items: [{
										xtype : 'button',
										text : 'Halfday',
										listeners : {
											click : 'onHalfdayBtnClick'
										}
									},{
										xtype : 'button',
										text : 'Ded 2nd Meal',
										listeners : {
											click : 'onDed2ndMealBtnClick'
										}
									},{
										xtype : 'button',
										text : 'Drive Time',
										listeners : {
											click : 'onDriveTimeBtnClick'
										}
									},{
										xtype : 'button',
										text : 'Unpaid Travel',
										listeners : {
											click : 'onUnpaidTravelBtnClick'
										}
									},{
										xtype : 'button',
										text : "Add'l Job Title",
										listeners : {
											click : 'onAdditionalJobTitleBtnClick'
										}
									},{
										xtype : 'button',
										text : "Add'l Work Locs",
										listeners : {
											click : 'onAdditionalWorkLocationBtnClick'
										}
									},{
										xtype : 'button',
										text : 'Status',
										listeners : {
											click : 'onStatusBtnClick'
										}
									},{
										xtype : 'button',
										text : 'On Prod',
										listeners : {
											click : 'onProdBtnClick'
										}
									},{
										xtype : 'button',
										text : 'Work Zone ',
										listeners : {
											click : 'onWorkZoneBtnClick'
										}
									},{
										xtype : 'button',
										text : 'NDB',
										listeners : {
											click : 'onNDBBtnClick'
										}
									},{
										xtype : 'button',
										text : 'Grace',
										listeners : {
											click : 'onGraceBtnClick'
										}
									},{
										xtype : 'button',
										text : 'Walking',
										listeners : {
											click : 'onWalkingBtnClick'
										}
									},{
										xtype : 'button',
										text : 'MP',
										listeners : {
											click : 'onMealPenaltyBtnClick'
										}
									},{
										xtype : 'button',
										text : 'Travel Times',
										listeners : {
											click : 'onTravelTimesBtnClick'
										}
									},{
										xtype : 'button',
										text : 'Keys',
										listeners : {
											click : 'onKeysBtnClick'
										}
									},{
										xtype : 'button',
										text : 'Days',
										listeners : {
											click : 'onDaysBtnClick'
										}
									},{
										xtype : 'button',
										text : 'Make Up',
										listeners : {
											click : 'onMakeUpBtnClick'
										}
									},{
										xtype : 'button',
										text : 'SAG Cbs',
										listeners : {
											click : 'onSagBtnClick'
										}
									},{
										xtype : 'button',
										text : 'CPJN',
										listeners : {
											click : 'onCPJNBtnClick'
										}
									},{
										xtype : 'button',
										text : 'Maintenance',
										listeners : {
											click : 'onMaintenanceBtnClick'
										}
									},{
										xtype : 'button',
										text : 'Truck Loading',
										listeners : {
											click : 'onTruckLoadingBtnClick'
										}
									},{
										xtype : 'button',
										text : 'Job Title',
										listeners : {
											click : 'onJobTitleBtnClick'
										}
									},{
										xtype : 'button',
										text : 'Day Split',
										listeners : {
											click : 'onDaySplitBtnClick'
										}
									},{
										xtype : 'button',
										text : "Add'l Work Location",
										listeners : {
											click : 'onAdditionalWorkLocationBtnClick'
										}
									}]
							 }, {
							        xtype: 'toolbar',
							        enableOverflow : true,
							        dock: 'bottom',
							        layout : {
							        	type : 'vbox',
							        	align : 'stretch'
							        },
							        items : [{
							        	//navigation buttons
							        	xtype : 'toolbar',
							        	enableOverflow : true,
							        	flex : 1,
							        	items: [ {
									        xtype : 'label'	,
									        text : '<<'
								        },
										{
											xtype : 'button',
											text : 'First',
											handler : 'onFirstBtnClick'
										},{
											xtype : 'button',
											text : 'Prev',
											handler : 'onPrevBtnClick'
										},{
											xtype : 'button',
											text : '< Flagged',
											handler : 'onFlaggedBtnClick'
										},{
											xtype : 'button',
											text : '< No TC',
											handler : 'onNoTimecardBtnClick'
										},{
											xtype : 'checkbox',
											labelWidth : 50,
											width : 80,
											labelSeparator : '',
											fieldLabel : 'Flagged'
										},{
											xtype : 'checkbox',
											labelWidth : 90,
											width : 120,
											labelSeparator : '',
											fieldLabel : 'Retain Columns'
										},
										{
											xtype : 'button',
											text : 'No TC >',
											handler : 'onNoTimecardBtnClick'
										},
										{
											xtype : 'button',
											text : 'Flagged >',
											//hidden : (sessionStorage.getItem("tc_forceNoFringeCalculation") == "1" ? false : true),
											handler : 'onFlaggedBtnClick'
										},
										{
											xtype : 'button',
											text : 'Next',
											//hidden : (sessionStorage.getItem("tc_forceNoFringeCalculation") == "1" ? false : true),
											handler : 'onNextBtnClick'
										},
										{
											xtype : 'button',
											text : 'Last',
											handler : 'onLastBtnClick'
										},
										{
											xtype : 'label',
											text : '>>'
										},
										{
											xtype : 'button',
											text : 'Save TK',
											handler : 'onSaveTkBtnClick'
										},
										{
											xtype : 'button',
											enableToggle : true,
											text : 'Allocations Print',
											handler : 'onAllocationPrintBtnClick'
										}]
							        },{
							        	// features button
							        	xtype : 'toolbar',
							        	enableOverflow : true,
							        	items: [ {
									        xtype : 'button'	,
									        text : 'Print',
									        handler : 'onPrintBtnClick'
								        },
										{
											xtype : 'button',
											text : 'Compute+Save',
											handler : 'onComputeAndSaveClick'
										},{
											xtype : 'button',
											text : 'Reimbursements',
											handler : 'onReimbursementsBtnClick'
										},{
											xtype : 'button',
											text : 'Refresh',
											handler : 'onRefreshBtnClick'
										},{
											xtype : 'button',
											text : 'Save Only',
											handler : 'onSaveOnlyBtnClick'
										},{
											xtype : 'button',
											text : 'Totals',
											handler : 'onTotalsBtnClick'
										},{
											xtype : 'button',
											text : 'Details',
											handler : 'onDetailsBtnClick'
										},
										{
											xtype : 'button',
											text : 'Rules',
											handler : 'onRulesBtnClick'
										},
										{
											xtype : 'button',
											text : 'Override',
											handler : 'onOverrideBtnClick'
										},
										{
											xtype : 'button',
											text : 'Split %',
											handler : 'onSplitPercentBtnClick'
										},
										{
											xtype : 'button',
											text : 'Split Units',
											handler : 'onSplitUnitsBtnClick'
										},
										{
											xtype : 'button',
											text : 'Fringes',
											handler : 'onFringesBtnClick'
										},
										{
											xtype : 'button',
											text : 'Recalc Fringes',
											handler : 'onRecalcFringesBtnClick'
										},
										{
											xtype : 'button',
											text : 'Deductions',
											handler : 'onDeductionsBtnClick'
										},{
											xtype : 'button',
											text : 'Allocations',
											handler : 'onAllocationsBtnClick'
										},
										{
											xtype : 'button',
											text : 'Sick/Vacation',
											handler : 'onSickVacationBtnClick'
										},
										{
											xtype : 'button',
											text : 'Help',
											handler : 'onHelpBtnClick'
										}]
							        },{
							        	// Notes
							        	xtype : 'toolbar',
							        	enableOverflow : true,
							        	items: [ {
									        xtype : 'textarea',
									        width : 300,
									        labelAlign : 'top',
									        labelClsExtra : 'timecardCls',
									        fieldLabel : 'Notes'
								        },
										{
											xtype : 'customnumberfield',
											labelClsExtra : 'timecardCls',
											fieldLabel : 'Estimated Gross',
											width : 100,
											labelAlign : 'top',
											decimalPrecision : 2,
											maxValue : 999999999,
											reference : 'estimatedGrossField'
										},{
											xtype : 'customnumberfield',
											fieldLabel : 'Employee Gross',
											labelClsExtra : 'timecardCls',
											width : 100,
											labelAlign : 'top',
											decimalPrecision : 2,
											maxValue : 999999999,
											reference : 'employeeGrossField'
										}]
							        }, {
							        	// Notes
							        	xtype : 'toolbar',
							        	enableOverflow : true,
							        	items: [{
											xtype : 'button',
											text : 'Duplicate Employee to following week',
											handler : 'onDuplicateEmployeeToFollowingWeekBtnClick'
										},{
											xtype : 'button',
											text : 'Input next timecard',
											handler : 'onInputNextTimecardBtnClick'
										},{
											xtype : 'button',
											text : 'Duplicate Employee & Times to following week',
											handler : 'onDuplicateEmployeeAndTimesToFollowingWeekBtnClick'
										},{
											xtype : 'button',
											text : 'Retain times for next timecard',
											handler : 'onRetainTimesForNextTimecardBtnClick'
										},
										{
											//Non venue help button
											xtype : 'button',
											text : 'Help',
											handler : 'onHelpBtnClick'
										}]
							        }]
							 //,
							        
							    /*    items: [ {
								        xtype : 'label'	,
								        text : '<<'
							        },
									{
										xtype : 'button',
										text : 'First',
										handler : 'onFirstBtnClick'
									},{
										xtype : 'button',
										text : 'Prev',
										handler : 'onPrevBtnClick'
									},{
										xtype : 'button',
										text : '< Flagged',
										handler : 'onFlaggedBtnClick'
									},{
										xtype : 'button',
										text : '< No TC',
										handler : 'onNoTimecardBtnClick'
									},{
										xtype : 'checkbox',
										labelWidth : 50,
										width : 80,
										labelSeparator : '',
										fieldLabel : 'Flagged'
									},{
										xtype : 'checkbox',
										labelWidth : 90,
										width : 120,
										labelSeparator : '',
										fieldLabel : 'Retain Columns'
									},
									{
										xtype : 'button',
										text : 'No TC >',
										handler : 'onNoTimecardBtnClick'
									},
									{
										xtype : 'button',
										text : 'Flagged >',
										//hidden : (sessionStorage.getItem("tc_forceNoFringeCalculation") == "1" ? false : true),
										handler : 'onFlaggedBtnClick'
									},
									{
										xtype : 'button',
										text : 'Next',
										//hidden : (sessionStorage.getItem("tc_forceNoFringeCalculation") == "1" ? false : true),
										handler : 'onNextBtnClick'
									},
									{
										xtype : 'button',
										text : 'Last',
										handler : 'onLastBtnClick'
									},
									{
										xtype : 'label',
										text : '>>'
									},
									{
										xtype : 'button',
										text : 'Save TK',
										handler : 'onSaveTkBtnClick'
									},
									{
										xtype : 'button',
										enableToggle : true,
										text : 'Allocations Print',
										handler : 'onAllocationPrintBtnClick'
									}]*/
							    }]
							} ]
				});
