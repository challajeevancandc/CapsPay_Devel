/**
 * Admin's rules - Change Of Day form
 * 
 * @author svangara
 */

Ext.define('CapsPay.view.adminview.rules.changeofday.ChangeOfDayForm', {
	extend : 'CapsPay.view.common.CustomForm',
	requires : [ 'CapsPay.view.common.CustomForm' ],
	xtype : 'rules-changeofdayform',
	bodyPadding : '5 0 5 10',
	autoScroll : true,
	isDuplicateBtn:true,
	layout : {
		type : 'anchor',
		align : 'stretch',
		pack : 'start'
	},
	fieldDefaults :{
		labelSeparator : ''
	},
	defaults : {
		labelWidth : 130,
		anchor : '100%'/*,
		maxWidth : 700*/
	},
	items : [
	         {
	        	 xtype : 'form',
	        	 border : false,
	        	 reference : 'changeOfDayInfoForm',
	        	 defaults : {
	        			labelWidth : 130,
	        			anchor : '100%'/*,
	        			maxWidth : 700*/
	        		},
	        	 items : [
	        	      	/* hidden field is used to save the form */
	        	    	{
	        	    		xtype : 'hiddenfield',
	        	    		name : 'changeOfDayRuleId'
	        	    	}, {
	        	    		xtype : 'hiddenfield',
	        	    		name : 'updateCount'
	        	    	},
	        	    	/* eof the hidden field */
	        	    	{
	        	    		xtype : 'customtextfield',
	        	    		fieldLabel : 'Rule Name',
	        	    		allowBlank : false,
	        	    		maxLength : 45,
	        	    		maxWidth : 500,
	        	    		reference : 'ruleNameField',
	        	    		name : 'ruleName'
	        	    	}, {
	        	    		xtype : 'customtextarea',
	        	    		fieldLabel : 'Description',
	        	    		allowBlank : false,
	        	    		maxWidth : 500,
	        	    		maxLength : 255,
	        	    		name : 'description'
	        	    	},{
	        	    		xtype : 'checkbox',
	        	    		fieldLabel : 'Is Active',
	        	    		allowBlank : false,
	        	    		inputValue : 1,
	        	    		uncheckedValue : 0,
	        	    		name : 'isActive'
	        	    	}
	        	          ]
	         
	         }
	         
	         
,
	{
		xtype : 'form',
		border : false,
		reference : 'detailForm',
		items : [
	         {
				xtype : 'hiddenfield',
				name : 'changeOfDayRuleDetailId'
	         },
	         {
					xtype : 'hiddenfield',
					name : 'changeOfDayRuleId'
		    },
			{
				xtype : 'fieldcontainer',
				fieldLabel : 'Effective Date',
				labelWidth : 130,
				layout : 'hbox',
				defaults : {
					padding : '0 0 0 10'
				},
				items : [ {
					xtype : 'datefield',
					allowBlank : false,
					/*width : '15%',*/
					maxWidth : 100,
					padding : '0 0 0 0',
					//value : new Date(),
					format : Helper.getDefaultDateFormat(),
					reference : 'effectiveDate',
					name : 'effectiveDate'
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					/*width : '15%',*/
					maxWidth : 100,
					valueField : 'effectiveDate',
					displayField : 'effectiveDate',
					reference : 'effectiveDateList',
					queryMode : 'local',
					bind : {
						store : '{changeOfDayEfectiveDateComboList}'
					},
					submitValue : false,
					name : 'effectiveDate',
					listeners : {
						select : 'onEffectiveDateSelect'
					}
				} ]
			},
			{
				xtype : 'checkbox',
				fieldLabel : 'Change Out (of Day)',
				labelWidth : 130,
				allowBlank : false,
				inputValue : 1,
				uncheckedValue : 0,
				name : 'isChangeOut'
			},
			{
				xtype : 'customnumberfield',
				fieldLabel : 'Out Time Of Day',
				labelWidth : 130,
				width : '35%',
				allowBlank : false,
				maxLength : 9,
				maxWidth : 200,
				name : 'outTimeOfDay'
			},
			{
				xtype : 'fieldcontainer',
				layout : 'hbox',
				items : [ {
					xtype : 'numberfield',
					fieldLabel : 'Elapsed Hours',
					hideTrigger : true,
					keyNavEnabled : false,
					mouseWheelEnabled : false,
					labelWidth : 130,
					width : '35%',
					maxValue : 24,
					maxWidth : 200,
					minValue : 0,
					allowDecimals : false,
					name : 'elapsedHours'
				}, {
					xtype : 'combo',
					selectOnFocus : true,
					fieldLabel : 'Condition',
					labelWidth : 60,
					width : '50%',
					maxWidth : 320,
					margin : '0 0 0 20px',
					valueField : 'hrsCondition',
					displayField : 'hrsConditionDesc',
					queryMode : 'local',
					 listConfig : {
					 minWidth : 255
					 },
					bind : {
						store : '{elapsedHrConditionList}'
					},
					name : 'elapsedHoursCondition'
				}
				]
			},
			{
				xtype : 'combo',
				selectOnFocus : true,
				fieldLabel : 'Process Option',
				labelWidth : 130,
				width : '35%',
				allowBlank : false,
			//	anchor : '70%',
				maxLength : 50,
				maxWidth : 390,
				valueField : 'processOption',
				displayField : 'processOptionDesc',
				queryMode : 'local',
				listConfig : {
					minWidth : 260
				 },
				bind : {
					store : '{processOptionList}'
				},
				name : 'processOption'
			},
			{
				xtype : 'checkbox',
				fieldLabel : 'Change Into (Day)',
				labelWidth : 130,
				allowBlank : false,
				inputValue : 1,
				uncheckedValue : 0,
				name : 'isChangeInto'
			},
			{
				xtype : 'customnumberfield',
				fieldLabel : 'In Time Of Day',
				width : '35%',
				labelWidth : 130,
				allowBlank : false,
				maxLength : 9,
				maxWidth : 200,
				name : 'inTimeOfDay'
			}
		         
		         ]
	},
	
	/*{
		xtype : 'fieldcontainer',
		fieldLabel : 'Effective Date',
		labelWidth : 130,
		layout : 'hbox',
		defaults : {
			padding : '0 0 0 10'
		},
		items : [ {
			xtype : 'datefield',
			width : '15%',
			maxWidth : 250,
			padding : '0 0 0 0',
			value : new Date(),
			format : Helper.getDefaultDateFormat(),
			reference : 'effectiveDate',
			name : 'effectiveDate'
		}, {
			xtype : 'combo',
			selectOnFocus : true,
			width : '15%',
			maxWidth : 250,
			valueField : 'effectiveDate',
			displayField : 'effectiveDate',
			reference : 'effectiveDateList',
			queryMode : 'local',
			bind : {
				store : '{changeOfDayEfectiveDateComboList}'
			},
			submitValue : false,
			name : 'effectiveDate',
			listeners : {
				select : 'onEffectiveDateSelect'
			}
		} ]
	},
	{
		xtype : 'checkbox',
		fieldLabel : 'Change Out (of Day)',
		allowBlank : false,
		inputValue : 1,
		uncheckedValue : 0,
		name : 'isChangeOut'
	},
	{
		xtype : 'customnumberfield',
		fieldLabel : 'Out Time Of Day',
		allowBlank : false,
		maxLength : 9,
		maxWidth : 200,
		name : 'outTimeOfDay'
	},
	{
		xtype : 'fieldcontainer',
		layout : 'hbox',
		items : [ {
			xtype : 'customnumberfield',
			fieldLabel : 'Elapsed Hours',
			labelWidth : 130,
			width : '30%',
			maxLength : 9,
			maxWidth : 200,
			name : 'elapsedHours'
		}, {
			xtype : 'combo',
			selectOnFocus : true,
			fieldLabel : 'Condition',
			labelWidth : 60,
			width : '30%',
			maxWidth : 205,
			margin : '0 0 0 20px',
			valueField : 'hrsCondition',
			displayField : 'hrsConditionDesc',
			queryMode : 'local',
			 listConfig : {
			 minWidth : 300
			 },
			bind : {
				store : '{elapsedHrConditionList}'
			},
			name : 'elapsedHoursCondition'
		}
		]
	},
	{
		xtype : 'combo',
		selectOnFocus : true,
		fieldLabel : 'Process Option',
		allowBlank : false,
//		anchor : '70%',
		maxLength : 50,
		maxWidth : 425,
		valueField : 'processOption',
		displayField : 'processOptionDesc',
		queryMode : 'local',
		 listConfig : {
		 minWidth : 300
		 },
		bind : {
			store : '{processOptionList}'
		},
		name : 'processOption'
	},
	{
		xtype : 'checkbox',
		fieldLabel : 'Change Into (Day)',
		allowBlank : false,
		inputValue : 1,
		uncheckedValue : 0,
		name : 'isChangeInto'
	},
	{
		xtype : 'customnumberfield',
		fieldLabel : 'In Time Of Day',
		allowBlank : false,
		maxLength : 9,
		maxWidth : 200,
		name : 'inTimeOfDay'
	},*/
	{
		xtype : 'container',
		layout : 'hbox',
		padding : '5 5 0 0',
		items : [ {
			xtype : 'displayfield',
			labelWidth : 130,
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