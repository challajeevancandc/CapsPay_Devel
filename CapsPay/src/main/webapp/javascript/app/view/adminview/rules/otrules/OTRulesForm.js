/**
 * overtime rules form
 * 
 * @author kshahu
 */

Ext.define('CapsPay.view.adminview.rules.otrules.OTRulesForm', {
	extend : 'CapsPay.view.common.CustomForm',
	// extend:'Ext.form.Panel',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'rules-otrulesform',
	bodyPadding : '5 0 5 0',
	autoScroll : true,
	isDuplicateBtn : true,
	layout : {
		type : 'vbox',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults : {
		labelSeparator : ''
	},
	items : [ {
		xtype : 'fieldset',
		border : '0 0 1 0',
		//border : false ,
		layout : {
			type : 'column'
		},
		items : [ {
			columnWidth : .5,
			xtype : 'container',
			layout : {
				type : 'vbox',
				align : 'stretch',
				pack : 'start'
			},
			items : [ {
				xtype : 'customtextfield',
				fieldLabel : 'idhgRule',
				labelWidth : 110,
				allowBlank : false,
				maxLength : 45,
				hidden : true,
				name : 'id'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Update Count',
				labelWidth : 110,
				allowBlank : false,
				maxLength : 45,
				hidden : true,
				name : 'updateCount'
			}, {
				xtype : 'customtextfield',
				fieldLabel : 'Rule Name',
				labelWidth : 110,
				allowBlank : false,
				maxLength : 45,
				name : 'ruleName'
			}, {
				xtype : 'customtextarea',
				fieldLabel : 'Description',
				labelWidth : 110,
				allowBlank : false,
				maxLength : 255,
				name : 'description'
			} ]

		}, {
			columnWidth : .5,
			xtype : 'container',
			margin : '0 0 0 20',
			layout : {
				type : 'vbox',
				align : 'stretch',
				pack : 'start'
			},
			items : [ {
				xtype : 'checkbox',
				fieldLabel : 'Active',
				checked : true,
				inputValue : 1,
				uncheckedValue : 0,
				name : 'isActive'
			}, {
				xtype : 'checkbox',
				fieldLabel : 'Generic Rule',
				inputValue : 1,
				uncheckedValue : 0,
				name : 'isStandardRule'
			} ]
		} ]
	},
	
	/////////////////////////////////////////////////////////////////////////////////////////////////////
		
	{
		xtype : 'fieldset',
		border : '0 0 1 0',
		autoHeight : true,
		layout : 'column',
		items : [
		         {
		        	columnWidth : .20,
		        	maxWidth : 210,
		        	xtype : 'container',
		        	layout :{
		        		type : 'vbox',
		        		align : 'stretch'
		        	},
		        	defaults : {
		        		labelWidth : 110
		        	},
		        	items : [{
		        		xtype : 'datefield',
		    			fieldLabel : 'Effective Date',
		    			name : 'effectiveDate'
		        	},{
		        		xtype : 'numberfield',
		    			hideTrigger : true,
		    			labelSeparator : '',
		    			labelWidth : 150,
		    			fieldLabel : ' Default Grid &nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp&nbsp 100',
		    			name : 'default100X'
		        	},
		        	{
		        		xtype : 'combo',
						selectOnFocus : true,
		    			fieldLabel : 'Rule Calc Method',
		    			labelWidth : 110,
		    			valueField : 'ruleCalcValue',
		    			displayField : 'ruleCalcValue',
		    			queryMode : 'local',
		    			// listConfig : {
		    			// minWidth : 200
		    			// },
		    			bind : {
		    				store : '{ruleCalcList}'
		    			},
		    			name : 'ruleCalcMethod'	
		        	},
		        	{
		        		xtype : 'combo',
						selectOnFocus : true,
		    			fieldLabel : 'Long Day Rule',
		    			labelWidth : 110,
		    			valueField : 'id',
		    			displayField : 'longDayName',
		    			queryMode : 'local',
		    			listConfig : {
		    				minWidth : 300
		    			},
		    			bind : {
		    				store : '{otLongDayRulesList}'
		    			},
		    			name : 'idRuleLongDay'
		        	}]
		         },
		         {
			        	columnWidth : .22,
			        	maxWidth : 250,
			        	xtype : 'container',
			        	margin : '0 0 0 10',
			        	layout :{
			        		type : 'vbox',
			        		align : 'stretch'
			        	},
			        	defaults : {
			        		labelWidth : 130
			        	},
			        	items : [{
			        		xtype : 'combo',
							selectOnFocus : true,
			    			fieldLabel : 'Effective-Dated Rows',
			    			name : 'effectiveDate'
			        	},
			        	{
			        		xtype : 'fieldcontainer',
			        		layout : {
			        			type : 'hbox',
			        			align : 'stretch'
			        		},
			        		items : [{
					        			xtype : 'numberfield',
				    			hideTrigger : true,
				    			labelWidth : 30,
				    			maxWidth : 90,
				    			fieldLabel : '150',
				    			labelSeparator : '',
				    			name : 'default150X'
			        		},{
			        			xtype : 'numberfield',
			        			margin : '0 0 0 10',
				    			hideTrigger : true,
				    			labelWidth : 30,
				    			maxWidth : 90,
				    			labelSeparator : '',
				    			fieldLabel : '200',
				    			name : 'default200X'
			        		}]
			        			
			        		
			        	},
			        	
			        	/*{
			        		xtype : 'numberfield',
			    			hideTrigger : true,
			    			labelWidth : 20,
			    			maxWidth : 70,
			    			fieldLabel : '150',
			    			labelSeparator : '',
			    			name : 'default150X'
			        	},*/
			        	
			        	{
			        		xtype : 'numberfield',
			    			maxLength : 9,
			    			maxWidth : 190,
			    			hideTrigger : true,
			    			fieldLabel : 'Week OT after',
			    			name : 'wkTot1x'
			        	},{
			        		xtype : 'checkbox',
			    			inputValue : 1,
			    			uncheckedValue : 0,
			    			fieldLabel : 'OT on Elapsed',
			    			name : 'otCalcElapsed'
			        	}]
			         },
			         {
				        	columnWidth : .21,
				        	maxWidth : 240,
				        	xtype : 'container',
				        	layout :{
				        		type : 'vbox',
				        		align : 'stretch'
				        	},
				        	margin : '0 0 0 10',
				        	defaults : {
				        		labelWidth : 140
				        	},
				        	items : [{
				        		xtype : 'textfield',
				    			fieldLabel : 'Blank',
				    			style : 'visibility : hidden'
				        	},
				        	{
				        		xtype : 'textfield',
				    			fieldLabel : 'Blank',
				    			style : 'visibility : hidden'
				        	},
				        	/*{
				        		xtype : 'numberfield',
				    			hideTrigger : true,
				    			labelWidth : 20,
				    			maxWidth : 70,
				    			labelSeparator : '',
				    			fieldLabel : '200',
				    			name : 'default200X'
				        	},*/
				        	
				        	{
				        		xtype : 'combo',
								selectOnFocus : true,
				    			fieldLabel : 'Week-total Calc Method',
				    			valueField : 'weekTotalValue',
				    			displayField : 'weekTotalValue',
				    			queryMode : 'local',
				    			// listConfig : {
				    			// minWidth : 200
				    			// },
				    			bind : {
				    				store : '{weekTotalList}'
				    			},
				    			name : 'wkTotCalcMethod'
				        	},{
				        		xtype : 'checkbox',
				    			inputValue : 1,
				    			uncheckedValue : 0,
				    			fieldLabel : 'Gold on Elapsed',
				    			name : 'goldCalcElapsed'
				        	}]
		         },
		         {
			        	columnWidth : .21,
			        	maxWidth : 240,
			        	xtype : 'container',
			        	margin : '0 0 0 10',
			        	layout :{
			        		type : 'vbox',
			        		align : 'stretch'
			        	},
			        	defaults : {
			        		labelWidth : 165
			        	},
			        	items : [{
			        		xtype : 'textfield',
			    			fieldLabel : 'Blank',
			    			style : 'visibility : hidden'
			        	},
			        	{
			        		xtype : 'textfield',
			    			fieldLabel : 'Blank',
			    			style : 'visibility : hidden'
			        	},{
			        		xtype : 'combo',
							selectOnFocus : true,
			    			fieldLabel : 'Days to Count for Work',
			    			valueField : 'daysToCountValue',
			    			displayField : 'daysToCountValue',
			    			queryMode : 'local',
			    			// listConfig : {
			    			// minWidth : 200
			    			// },
			    			bind : {
			    				store : '{daysToCountList}'
			    			},
			    			name : 'wkTotDaysToCount'
			        	},{
			        		xtype : 'checkbox',
			        		inputValue : 1,
			        		uncheckedValue : 0,
			    			fieldLabel : 'Include Travel in Work Total',
			    			name : 'wkTotIncludeTravel'
			        	}]
			         },
			         {
				        	columnWidth : .16,
				        	maxWidth : 180,
				        	xtype : 'container',
				        	margin : '0 0 0 10',
				        	layout :{
				        		type : 'vbox',
				        		align : 'stretch'
				        	},
				        	defaults : {
				        		labelWidth : 120
				        	},
				        	items : [{
				        		xtype : 'textfield',
				    			fieldLabel : 'Blank',
				    			style : 'visibility : hidden'
				        	},
				        	{
				        		xtype : 'textfield',
				    			fieldLabel : 'Blank',
				    			style : 'visibility : hidden'
				        	},{
				        		xtype : 'textfield',
				    			fieldLabel : 'Blank',
				    			style : 'visibility : hidden'
				        	},{
				        		xtype : 'numberfield',
				    			maxLength : 5,
				    			hideTrigger : true,
				    			labelWidth : 120,
				    			fieldLabel : 'Daily Unpaid Travel',
				    			name : 'dailyUnpaidTravel'
				        	}]
				         }
		        
		]
	},
	
	
	
	/////////////////////////////////////////////////////////////////////////////////////////////////////
	
	
	
	/* first Row 
	{
		xtype : 'container',
		defaults : {
			padding : '0 0 0 10'
		},
		layout : {
			type : 'column',
			pack : 'start'
		},
		items : [ {
			columnWidth : .25,
			xtype : 'datefield',
			fieldLabel : 'Effective Date',
			labelWidth : 110,
			name : 'effectiveDate'
		}, {
			columnWidth : .3,
			xtype : 'combo',
														selectOnFocus : true,
			labelWidth : 140,
			fieldLabel : 'Effective-Dated Rows',
			name : 'effectiveDate'
		}, {
			columnWidth : .1,
			xtype : 'label',
			labelWidth : 100,
			text : 'Default Grid'
		}, {
			columnWidth : .1,
			xtype : 'numberfield',
			hideTrigger : true,
			labelWidth : 20,
			labelSeparator : '',
			fieldLabel : '100',
			name : 'default100X'
		}, {
			columnWidth : .1,
			xtype : 'numberfield',
			hideTrigger : true,
			labelWidth : 20,
			labelSeparator : '',
			fieldLabel : '150',
			name : 'default150X'
		}, {
			columnWidth : .1,
			xtype : 'numberfield',
			hideTrigger : true,
			labelWidth : 20,
			labelSeparator : '',
			fieldLabel : '200',
			name : 'default200X'
		} ]
	},
	 end of first Row 

	 second Row 

	{
		xtype : 'container',
		defaults : {
			padding : '5 0 0 10'
		},
		layout : {
			type : 'column',
			pack : 'start'
		},
		items : [ {
			columnWidth : .25,
			xtype : 'combo',
														selectOnFocus : true,
			fieldLabel : 'Rule Calc Method',
			labelWidth : 110,
			valueField : 'ruleCalcValue',
			displayField : 'ruleCalcValue',
			queryMode : 'local',
			// listConfig : {
			// minWidth : 200
			// },
			bind : {
				store : '{ruleCalcList}'
			},
			name : 'ruleCalcMethod'
		}, {
			columnWidth : .20,
			xtype : 'numberfield',
			labelWidth : 140,
			maxLength : 9,
			hideTrigger : true,
			fieldLabel : 'Week OT after',
			name : 'wkTot1x'
		}, {
			columnWidth : .22,
			xtype : 'combo',
														selectOnFocus : true,
			labelWidth : 150,
			fieldLabel : 'Week-total Calc Method',
			valueField : 'weekTotalValue',
			displayField : 'weekTotalValue',
			queryMode : 'local',
			// listConfig : {
			// minWidth : 200
			// },
			bind : {
				store : '{weekTotalList}'
			},
			name : 'wkTotCalcMethod'
		}, {
			columnWidth : .22,
			xtype : 'combo',
														selectOnFocus : true,
			labelWidth : 150,
			fieldLabel : 'Days to Count for Work',
			valueField : 'daysToCountValue',
			displayField : 'daysToCountValue',
			queryMode : 'local',
			// listConfig : {
			// minWidth : 200
			// },
			bind : {
				store : '{daysToCountList}'
			},
			name : 'wkTotDaysToCount'
		} ]
	},

	 end of second Row 

	 third Row 

	{
		xtype : 'container',
		defaults : {
			padding : '5 0 0 10'
		},
		layout : {
			type : 'column',
			pack : 'start'
		},
		items : [ {
			columnWidth : .25,
			xtype : 'combo',
														selectOnFocus : true,
			fieldLabel : 'Long Day Rule',
			labelWidth : 110,
			valueField : 'id',
			displayField : 'longDayName',
			queryMode : 'local',
			listConfig : {
				minWidth : 300
			},
			bind : {
				store : '{otLongDayRulesList}'
			},
			name : 'idRuleLongDay'
		}, {
			columnWidth : .12,
			xtype : 'checkbox',
			labelWidth : 100,
			inputValue : 1,
			uncheckedValue : 0,
			fieldLabel : 'OT on Elapsed',
			name : 'otCalcElapsed'
		},

		{
			columnWidth : .13,
			xtype : 'checkbox',
			labelWidth : 100,
			inputValue : 1,
			uncheckedValue : 0,
			fieldLabel : 'Gold on Elapsed',
			name : 'goldCalcElapsed'
		}, {
			columnWidth : .2,
			xtype : 'checkbox',
			labelWidth : 170,
			fieldLabel : 'Include Travel in Work Total',
			name : 'wkTotIncludeTravel'
		}, {
			columnWidth : .2,
			xtype : 'numberfield',
			maxLength : 5,
			hideTrigger : true,
			labelWidth : 120,
			fieldLabel : 'Daily Unpaid Travel',
			name : 'dailyUnpaidTravel'
		} ]
	},*/

	/* end of third Row */

	/* forth Row */

	
	
    /////////////////////////////////////////Rule Grid//////////////////////////////////////////////////////
	{
		xtype : 'fieldset',
		//frame : true ,
		border : '0 0 1 0',
		//border : false,
		layout :{
			type : 'vbox',
			align : 'stretch'
		},
		items : [
		         
{
		xtype : 'container',
		defaults : {
			padding : '5 0 0 10'
		},
		layout : {
			type : 'column',
			pack : 'start'
		},
		items : [ {
			// columnWidth:.25,
			xtype : 'displayfield',
			padding : '5 0 0 0',
			fieldLabel : 'Display',
			labelStyle : 'visibility:hidden',
			labelWidth : 110
		}, {
			columnWidth : .04,
			padding : '45 0 0 0',
			xtype : 'displayfield',
			value : '100'
		}, {
			columnWidth : .04,
			padding : '45 0 0 0',
			xtype : 'displayfield',
			value : '150'
		}, {
			columnWidth : .04,
			padding : '45 0 0 0',
			xtype : 'displayfield',
			value : '200'
		}, {
			columnWidth : .04,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '45 0 0 0',
			value : '250'
		}, {
			columnWidth : .04,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '45 0 0 0',
			value : '300'
		}, {
			columnWidth : .04,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '45 0 0 0',
			value : '400'
		}, {
			columnWidth : .04,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '45 0 0 0',
			value : '500'
		}, {
			columnWidth : .04,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '45 0 0 0',
			value : '600'
		}, {
			columnWidth : .04,
			xtype : 'label',
			padding : '42 0 0 5',
			text : 'Gold after'
		}, {
			columnWidth : .05,
			xtype : 'displayfield',
			value : 'Gold<br> Rnd <br>1st Hr'
		}, {
			columnWidth : .05,
			xtype : 'displayfield',
			value : 'Apply<br> OT<br> Ceiling'
		}, {
			columnWidth : .04,
			xtype : 'label',
			text : ''
		}, {
			columnWidth : .06,
			xtype : 'displayfield',
			value : 'Short<br> Week<br> Proration <br>%'
		}, {
			columnWidth : .05,
			xtype : 'displayfield',
			value : 'Travel<br> Min <br>Mult'
		}, {
			columnWidth : .05,
			xtype : 'displayfield',
			value : 'Travel <br>Max<br> Mult'
		}, {
			columnWidth : .07,
			xtype : 'displayfield',
			value : 'Travel <br>Incl. In<br> Min Call'
		}, {
			columnWidth : .07,
			xtype : 'displayfield',
			value : 'Travel > <br>MC Cnts <br>To Gold'
		}, {
			columnWidth : .07,
			width : 100,
			padding : '5 0 0 20',
			xtype : 'label',
			text : 'Premium Day'
		} ]
	},
	/* end of forth Row */

	/* fifth Row */
	{
		xtype : 'container',
		defaults : {
			padding : '5 0 0 10'
		},
		layout : {
			type : 'column',
			pack : 'start'
		},
		items : [ {
			// columnWidth:.10,
			padding : '5 0 0 0',
			xtype : 'displayfield',
			fieldLabel : 'Day 1-5',
			labelWidth : 110
		}, {
			xtype:'hiddenfield',
			name : 'dayCode',
			value : '5'
		},{
			columnWidth : .04,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 0',
			maxLength : 6,
			name : 'r1100x'
		}, {
			columnWidth : .04,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 0',
			maxLength : 6,
			name : 'r2150x'
		}, {
			columnWidth : .04,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 0',
			maxLength : 6,
			name : 'r3200x'
		}, {
			columnWidth : .04,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 0',
			maxLength : 6,
			name : 'r4Hours'
		}, {
			columnWidth : .04,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 0',
			maxLength : 6,
			name : 'r5Hours'
		}, {
			columnWidth : .04,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 0',
			maxLength : 6,
			name : 'r6Hours'
		}, {
			columnWidth : .04,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 0',
			maxLength : 6,
			name : 'r7Hours'
		}, {
			columnWidth : .04,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 0',
			maxLength : 6,
			name : 'r8Hours'
		}, {
			columnWidth : .04,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 2',
			maxLength : 9,
			name : 'goldTimeAfter'
		}, {
			columnWidth : .04,
			margin : '0 0 0 10px',
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			name:'goldTimeRound1stHour',
			fieldLabel : ''
		}, {
			columnWidth : .04,
			xtype : 'checkbox',
			margin : '0 0 0 10px',
			inputValue : 1,
			uncheckedValue : 0,
			name:'applyOTCeiling',
			fieldLabel : ''
		}, {
			columnWidth : .04,
			xtype : 'label',
			text : ''
		}, {
			columnWidth : .06,
			xtype : 'numberfield',
			hideTrigger : true,
			maxLength : 6,
			name : 'shortWeekProrationPercent'
		}, {
			columnWidth : .05,
			xtype : 'numberfield',
			hideTrigger : true,
			maxLength : 3,
			name : 'travelMinMult'
		}, {
			columnWidth : .05,
			xtype : 'numberfield',
			hideTrigger : true,
			maxLength : 3,
			name : 'travelMaxMult'
		}, {
			columnWidth : .07,
			xtype : 'checkbox',
			margin : '0 0 0 10px',
			inputValue : 1,
			uncheckedValue : 0,
			name:'travelIncludedInMinCall',
			fieldLabel : ''
		}, {
			columnWidth : .07,
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			name:'travelOutsideMcCountsToGold',
			fieldLabel : ''
		}, {
			columnWidth : .07,
			// margin:'0px 0px 0px 0px',
			style : "margin:0 0 0 0 !important;",
			xtype : 'numberfield',
			hideTrigger : true,
			maxLength : 3,
			name : 'otPremium'
		} ]
	},
	/* end of fifth Row */

	/* six Row */

	{
		xtype : 'container',
		defaults : {
			padding : '5 0 0 10'
		},
		layout : {
			type : 'column',
			pack : 'start'
		},
		items : [ {
			// columnWidth:.10,
			padding : '5 0 0 0',
			xtype : 'displayfield',
			fieldLabel : 'Day 6',
			labelWidth : 110
		}, {
			xtype:'hiddenfield',
			name : 'dayCode',
			value : '6'
		},{
			columnWidth : .04,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 0',
			maxLength : 6,
			name : 'r1100x'
		}, {
			columnWidth : .04,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 0',
			maxLength : 6,
			name : 'r2150x'
		}, {
			columnWidth : .04,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 0',
			maxLength : 6,
			name : 'r3200x'
		}, {
			columnWidth : .04,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 0',
			maxLength : 6,
			name : 'r4Hours'
		}, {
			columnWidth : .04,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 0',
			maxLength : 6,
			name : 'r5Hours'
		}, {
			columnWidth : .04,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 0',
			maxLength : 6,
			name : 'r6Hours'
		}, {
			columnWidth : .04,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 0',
			maxLength : 6,
			name : 'r7Hours'
		}, {
			columnWidth : .04,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 0',
			maxLength : 6,
			name : 'r8Hours'
		}, {
			columnWidth : .04,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 2',
			maxLength : 9,
			name : 'goldTimeAfter'
		}, {
			columnWidth : .04,
			margin : '0 0 0 10px',
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			name:'goldTimeRound1stHour',
			fieldLabel : ''
		}, {
			columnWidth : .04,
			xtype : 'checkbox',
			margin : '0 0 0 10px',
			inputValue : 1,
			uncheckedValue : 0,
			name:'applyOTCeiling',
			fieldLabel : ''
		}, {
			columnWidth : .04,
			xtype : 'label',
			text : ''
		}, {
			columnWidth : .06,
			xtype : 'numberfield',
			hideTrigger : true,
			maxLength : 6,
			name : 'shortWeekProrationPercent'
		}, {
			columnWidth : .05,
			xtype : 'numberfield',
			hideTrigger : true,
			maxLength : 3,
			name : 'travelMinMult'
		}, {
			columnWidth : .05,
			xtype : 'numberfield',
			hideTrigger : true,
			maxLength : 3,
			name : 'travelMaxMult'
		}, {
			columnWidth : .07,
			xtype : 'checkbox',
			margin : '0 0 0 10px',
			inputValue : 1,
			uncheckedValue : 0,
			name:'travelIncludedInMinCall',
			fieldLabel : ''
		}, {
			columnWidth : .07,
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			name:'travelOutsideMcCountsToGold',
			fieldLabel : ''
		}, {
			columnWidth : .07,
			// margin:'0px 0px 0px 0px',
			style : "margin:0 0 0 0 !important;",
			xtype : 'numberfield',
			hideTrigger : true,
			maxLength : 3,
			name : 'otPremium'
		} ]
	},
	/* end of six Row */

	/* seven row */
	{
		xtype : 'container',
		defaults : {
			padding : '5 0 0 10'
		},
		layout : {
			type : 'column',
			pack : 'start'
		},
		items : [ {
			// columnWidth:.10,
			padding : '5 0 0 0',
			xtype : 'displayfield',
			fieldLabel : 'Day 7',
			labelWidth : 110
		}, {
			xtype:'hiddenfield',
			name : 'dayCode',
			value : '7'
		},{
			columnWidth : .04,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 0',
			maxLength : 6,
			name : 'r1100x'
		}, {
			columnWidth : .04,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 0',
			maxLength : 6,
			name : 'r2150x'
		}, {
			columnWidth : .04,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 0',
			maxLength : 6,
			name : 'r3200x'
		}, {
			columnWidth : .04,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 0',
			maxLength : 6,
			name : 'r4Hours'
		}, {
			columnWidth : .04,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 0',
			maxLength : 6,
			name : 'r5Hours'
		}, {
			columnWidth : .04,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 0',
			maxLength : 6,
			name : 'r6Hours'
		}, {
			columnWidth : .04,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 0',
			maxLength : 6,
			name : 'r7Hours'
		}, {
			columnWidth : .04,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 0',
			maxLength : 6,
			name : 'r8Hours'
		}, {
			columnWidth : .04,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 2',
			maxLength : 9,
			name : 'goldTimeAfter'
		}, {
			columnWidth : .04,
			margin : '0 0 0 10px',
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			name:'goldTimeRound1stHour',
			fieldLabel : ''
		}, {
			columnWidth : .04,
			xtype : 'checkbox',
			margin : '0 0 0 10px',
			inputValue : 1,
			uncheckedValue : 0,
			name:'applyOTCeiling',
			fieldLabel : ''
		}, {
			columnWidth : .04,
			xtype : 'label',
			text : ''
		}, {
			columnWidth : .06,
			xtype : 'numberfield',
			hideTrigger : true,
			maxLength : 6,
			name : 'shortWeekProrationPercent'
		}, {
			columnWidth : .05,
			xtype : 'numberfield',
			hideTrigger : true,
			maxLength : 3,
			name : 'travelMinMult'
		}, {
			columnWidth : .05,
			xtype : 'numberfield',
			hideTrigger : true,
			maxLength : 3,
			name : 'travelMaxMult'
		}, {
			columnWidth : .07,
			xtype : 'checkbox',
			margin : '0 0 0 10px',
			inputValue : 1,
			uncheckedValue : 0,
			name:'travelIncludedInMinCall',
			fieldLabel : ''
		}, {
			columnWidth : .07,
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			name:'travelOutsideMcCountsToGold',
			fieldLabel : ''
		}, {
			columnWidth : .07,
			// margin:'0px 0px 0px 0px',
			style : "margin:0 0 0 0 !important;",
			xtype : 'numberfield',
			hideTrigger : true,
			maxLength : 3,
			name : 'otPremium'
		} ]
	},

	/* end of seven row */

	/* eight row */
	{
		xtype : 'container',
		defaults : {
			padding : '5 0 0 10'
		},
		layout : {
			type : 'column',
			pack : 'start'
		},
		items : [ {
			// columnWidth:.10,
			padding : '5 0 0 0',
			xtype : 'displayfield',
			fieldLabel : 'Holiday',
			labelWidth : 110
		}, {
			xtype:'hiddenfield',
			name : 'dayCode',
			value : 'H'
		}, {
			columnWidth : .04,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 0',
			maxLength : 6,
			name : 'r1100x'
		}, {
			columnWidth : .04,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 0',
			maxLength : 6,
			name : 'r2150x'
		}, {
			columnWidth : .04,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 0',
			maxLength : 6,
			name : 'r3200x'
		}, {
			columnWidth : .04,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 0',
			maxLength : 6,
			name : 'r4Hours'
		}, {
			columnWidth : .04,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 0',
			maxLength : 6,
			name : 'r5Hours'
		}, {
			columnWidth : .04,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 0',
			maxLength : 6,
			name : 'r6Hours'
		}, {
			columnWidth : .04,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 0',
			maxLength : 6,
			name : 'r7Hours'
		}, {
			columnWidth : .04,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 0',
			maxLength : 6,
			name : 'r8Hours'
		}, {
			columnWidth : .04,
			xtype : 'numberfield',
			hideTrigger : true,
			padding : '5 0 0 2',
			maxLength : 9,
			name : 'goldTimeAfter'
		}, {
			columnWidth : .04,
			margin : '0 0 0 10px',
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			name:'goldTimeRound1stHour',
			fieldLabel : ''
		}, {
			columnWidth : .04,
			xtype : 'checkbox',
			margin : '0 0 0 10px',
			inputValue : 1,
			uncheckedValue : 0,
			name:'applyOTCeiling',
			fieldLabel : ''
		}, {
			columnWidth : .04,
			xtype : 'label',
			text : ''
		}, {
			columnWidth : .06,
			xtype : 'numberfield',
			hideTrigger : true,
			maxLength : 6,
			name : 'shortWeekProrationPercent'
		}, {
			columnWidth : .05,
			xtype : 'numberfield',
			hideTrigger : true,
			maxLength : 3,
			name : 'travelMinMult'
		}, {
			columnWidth : .05,
			xtype : 'numberfield',
			hideTrigger : true,
			maxLength : 3,
			name : 'travelMaxMult'
		}, {
			columnWidth : .07,
			xtype : 'checkbox',
			margin : '0 0 0 10px',
			inputValue : 1,
			uncheckedValue : 0,
			name:'travelIncludedInMinCall',
			fieldLabel : ''
		}, {
			columnWidth : .07,
			xtype : 'checkbox',
			inputValue : 1,
			uncheckedValue : 0,
			name:'travelOutsideMcCountsToGold',
			fieldLabel : ''
		}, {
			columnWidth : .07,
			// margin:'0px 0px 0px 0px',
			style : "margin:0 0 0 0 !important;",
			xtype : 'numberfield',
			hideTrigger : true,
			maxLength : 3,
			name : 'otPremium'
		} ]
	}
		         
		         ]
	},
	
	//////////////////////////////////////////End of Rule Grid //////////////////////////////////////////////
	
	
	{
		xtype : 'container',
		layout : 'hbox',
		padding : '0 5 0 10',
		items : [ {
			xtype : 'displayfield',
			labelWidth : 110,
			fieldLabel : 'Last updated By'
		}, {
			xtype : 'displayfield',
			name : 'updateUser'
		}, {
			xtype : 'displayfield',
			labelSeparator : '',
			margin : '0 0 0 10',
			labelWidth : 10,
			fieldLabel : ' @ '
		}, {
			xtype : 'displayfield',
			margin : '0 0 0 10',
			name : 'updateDatetime'
		} ]
	}  ]
});