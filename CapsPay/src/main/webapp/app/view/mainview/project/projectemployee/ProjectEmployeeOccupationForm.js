/**
 * Main's project - Project Employees form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.mainview.project.projectemployee.ProjectEmployeeOccupationForm',
{
	extend : 'Ext.form.Panel',
	requires : [ 'Ext.form.Panel', 'Ext.button.Button',
			'CapsPay.view.common.CustomTextField' ],
	xtype : 'project-projectemployeeoccupationform',
//	bodyPadding : '5 10 5 10',
	autoScroll : true,
	defaults : {
		xtype : 'customtextfield',
		layout : 'anchor'
	},
	
	items : [
			 {
					xtype : 'form',
					border : false,
					reference : 'projectemployeeoccupationform',
					margin : '10 0 0 0',
					items : [
							
							{
								xtype : 'container',
								layout : {
									type : 'vbox',
									pack : 'start'
								},
								items : [
										{
											xtype : 'form',
											border : false,
											layout : 'hbox',
											defaults : {
												width : 80
											},
											items : [
													{
														xtype : 'label',
														html : '',
														width : 90
													},
													{
														xtype : 'label',
														html : '<br><br>Occupation',
														width : 130,
														labelWidth : 130
													},
													{
														xtype : 'label',
														margin : '0 0 0 10',
														html : '<br><br>Pay Rate',
														width : 72
													},
													{
														xtype : 'label',
														margin : '0 0 0 10',
														html : '<br><br>Unit',
														width : 55
													},
													{
														xtype : 'label',
														margin : '0 0 0 10',
														html : '<br>Pay Prem. OT',
														width : 75
													},
													{
														xtype : 'label',
														margin : '0 0 0 10',
														html : 'Ot Premium Based on (hrs)',
														labelWidth : 200,
														width : 72
													}, {
														xtype : 'label',
														margin : '0 0 0 10',
														html : '<br><br>Hourly Pay',
														width : 72
													},{
														xtype : 'label',
														margin : '0 0 0 10',
														html : '<br>Scale OT Rate',
														width : 72
													},{
														xtype : 'label',
														margin : '0 0 0 10',
														html : '<br><br>Gty Days',
														width : 70
													},{
														xtype : 'label',
														margin : '0 0 0 10',
														html : '<br><br>Gty Hours',
														width : 70
													},{
														xtype : 'label',
														margin : '0 0 0 10',
														html : '<br><br>Prod Fee',
														width : 70
													},{
														xtype : 'label',
														margin : '0 0 0 10',
														html : '<br><br>Units',
														width : 55
													}, {
														xtype : 'label',
														margin : '0 0 0 10',
														html : '<br>Prod Fee Cap',
														width : 70
													} ]
										},
										{
											xtype : 'form',
											border : false,
											layout : 'hbox',
											margin : '5 0 0 0',
											defaults : {
												width : 80
											},
											items : [
													{
														xtype : 'label',
														html : 'Studio',
														width : 90
													},
													{
														xtype : 'combo',
														fieldLabel : '',
														labelWidth : 130,
														width : 130,
														name : 'contractUnionScheduleOccupationId'
														
													},
													{
														xtype : 'customnumberfield',
														margin : '0 0 0 10',
														maxValue : 9999999,
														decimalPrecision : 6,
														maxLength : 20,
														fieldLabel : '',
														width : 72,
														name : 'payRate'
													},
													{
														xtype : 'combo',
														margin : '0 0 0 10',
														fieldLabel : '',
														selectOnFocus : true,
														queryMode : 'local',
														forceSelection : true,
														width : 55,
														name : 'rateUnits'
													},
													{
														xtype : 'checkbox',
														margin : '0 0 0 10',
														fieldLabel : '',
														width : 75,
														name : 'isPayPremiumOT'
													},
													{
														xtype : 'customnumberfield',
														margin : '0 0 0 10',
														fieldLabel : '',
														width : 72,
														maxValue : 9999999,
														decimalPrecision : 6,
														maxLength : 20,
														name : 'payPremiumOTBasedOn'
													},
													{
														xtype : 'customnumberfield',
														margin : '0 0 0 10',
														fieldLabel : '',
														width : 72,
														maxValue : 9999999,
														decimalPrecision : 6,
														maxLength : 20,
														name : 'hourlyPayRate'
													},
													{
														xtype : 'customnumberfield',
														margin : '0 0 0 10',
														fieldLabel : '',
														width : 72,
														maxValue : 9999999,
														decimalPrecision : 6,
														maxLength : 20,
														name : 'hourlyOTRate'
													},
													{
														xtype : 'customnumberfield',
														margin : '0 0 0 10',
														fieldLabel : '',
														width : 70,
														maxValue : 7,
														maxLength : 1,
														name : 'guaranteeDays'
													},
													{
														xtype : 'customnumberfield',
														margin : '0 0 0 10',
														fieldLabel : '',
														width : 70,
														maxValue : 99,
														maxLength : 6,
														name : 'guaranteeHours'
													},
													{
														xtype : 'customnumberfield',
														margin : '0 0 0 10',
														maxValue : 9999999,
														decimalPrecision : 2,
														maxLength : 20,
														fieldLabel : '',
														width : 70,
														name : 'productionFee'
													},
													{
														xtype : 'combo',
														margin : '0 0 0 10',
														fieldLabel : '',
														selectOnFocus : true,
														queryMode : 'local',
														forceSelection : true,
														width : 55,
														name : 'productionFeeUnits'
													},
													{
														xtype : 'customnumberfield',
														margin : '0 0 0 10',
														maxValue : 9999999,
														decimalPrecision : 2,
														maxLength : 20,
														fieldLabel : '',
														width : 70,
														name : 'productionFeeCap'
													}]
										},
										{
											xtype : 'form',
											border : false,
											layout : 'hbox',
											margin : '5 0 0 0',
											defaults : {
												width : 80
											},
											items : [
													{
														xtype : 'label',
														html : 'Distant',
														width : 90
													},
													{
														xtype : 'displayfield',
														fieldLabel : '',
														labelStyle : 'visibility:hidden;',
														width : 130,
														labelWidth : 130
													},
													{
														xtype : 'customnumberfield',
														margin : '0 0 0 10',
														maxValue : 9999999,
														decimalPrecision : 6,
														maxLength : 20,
														fieldLabel : '',
														width : 72,
														name : 'distantPayRate'
													},
													{
														xtype : 'displayfield',
														margin : '0 0 0 10',
														fieldLabel : '',
														labelStyle : 'visibility:hidden;',
														width : 55
													},
													{
														xtype : 'displayfield',
														margin : '0 0 0 10',
														labelStyle : 'visibility:hidden;',
														fieldLabel : '',
														width : 75
													},
													{
														xtype : 'customnumberfield',
														margin : '0 0 0 10',
														fieldLabel : '',
														width : 72,
														maxValue : 9999999,
														decimalPrecision : 6,
														maxLength : 20,
														name : 'distantPayPremiumOTBasedOn'
													},
													{
														xtype : 'customnumberfield',
														margin : '0 0 0 10',
														fieldLabel : '',
														width : 72,
														maxValue : 9999999,
														decimalPrecision : 6,
														maxLength : 20,
														name : 'distantHourlyPayRate'
													},
													{
														xtype : 'customnumberfield',
														margin : '0 0 0 10',
														fieldLabel : '',
														width : 72,
														maxValue : 9999999,
														decimalPrecision : 6,
														maxLength : 20,
														name : 'distantHourlyOTRate'
													},
													{
														xtype : 'customnumberfield',
														margin : '0 0 0 10',
														fieldLabel : '',
														width : 70,
														maxValue : 7,
														maxLength : 1,
														name : 'distantGuaranteeDays'
													},
													{
														xtype : 'customnumberfield',
														margin : '0 0 0 10',
														fieldLabel : '',
														width : 70,
														maxValue : 99,
														maxLength : 6,
														name : 'distantGuaranteeHours'
													},
													{
														xtype : 'customnumberfield',
														margin : '0 0 0 10',
														fieldLabel : '',
														width : 70,
														maxValue : 9999999,
														maxLength : 20,
														name : 'distantProductionFee'
													},
													{
														xtype : 'displayfield',
														margin : '0 0 0 10',
														labelStyle : 'visibility:hidden;',
														fieldLabel : '',
														width : 55
													},
													{
														xtype : 'customnumberfield',
														margin : '0 0 0 10',
														fieldLabel : '',
														width : 70,
														maxValue : 9999999,
														maxLength : 20,
														name : 'distantProductionFeeCap'
													}]
										}
							
								]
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
									width : 90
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
									width : 90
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
									width : 90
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
				}
			
			 ]

});