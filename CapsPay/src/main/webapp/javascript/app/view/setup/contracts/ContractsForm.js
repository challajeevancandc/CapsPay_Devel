/**
 * setup-contracts form
 * @author kshahu
 */

Ext.define('CapsPay.view.setup.contracts.ContractsForm',{
	extend:'CapsPay.view.common.CommonForm',
	requires:['CapsPay.view.common.CommonForm'],
	xtype:'setupcontractsform',
	bodyPadding:'20 10 20 10',
	autoScroll:true,
	layout:{
		type:'anchor',
		align:'stretch',
		pack:'start'
	},
	
	items:[
			{
				xtype:'textfield',
				fieldLabel:'IdContract',
				hidden:true,
				labelWidth:180,
				name:'id',
				anchor:'70%'
			},
			{
				xtype:'textfield',
				fieldLabel:'IsDeleted',
				hidden:true,
				labelWidth:180,
				name:'deleted',
				anchor:'70%'
			},
	       {
				xtype:'textfield',
				fieldLabel:'Contract Name',
				 maxLength:128,
				allowBlank:false,
				labelWidth:180,
				name:'contractName',
				reference:'contractName',
				anchor:'70%'
	       },
	       {
	    	   xtype:'textarea',
	    	   fieldLabel:'Description',
	    	   allowBlank:false,
	    	   labelWidth:180,
	    	   name:'description',
	    	   reference:'description',
	    	   anchor:'70%'
	       },
	       {
	    	   xtype:'panel',
	    	   anchor:'70%',
	    	   layout:'column',
	    	   defaults:{
	    			 xtype:'checkbox',
	    			 inputValue:1,
	    		     uncheckedValue:0
	    		},
	    	   border:false,
	    	   items:[{
	    		   columnWidth:.5,
	    		   xtype:'container',
	    		   layout:{
	    			    type:'vbox',
	    			    align:'stretch',
	    				pack:'start'
	    		   },
	    		   defaults:{
	    			   labelWidth:180,
	    			   xtype:'checkbox',
		    		   inputValue:1,
		    		   uncheckedValue:0
	    		   },
	    		   items:[{
	    			   xtype:'app-commoncombo',
		    	       bind:{store:'{contractTypeList}'},
		    	       valueField:'value',
		    	       displayField:'value',
		    	       listConfig :{
		    	    	   minWidth:300
		        	   },
		        	   queryMode:'local',
	    			   fieldLabel:'Contract Type',
	    			   forceSelection:true,
	    			   allowBlank:false,
	    			   name:'contractType'
	    		   },
	    		   {
	    			   xtype:'combo',
		    	       bind:{store:'{timeRoundingDayMinsList}'},
		    	       listConfig :{
		    	    	   minWidth:300
		        	   },
		        	   queryMode:'local',
		    	       valueField:'value',
		    	       displayField:'description',
	    			   fieldLabel:'Time Rounding Day Mins',
	    			   forceSelection:true,
	    			   allowBlank:false,
	    			   name:'timeRoundingDayMins'
	    		   },
	    		   {
	    			   xtype:'combo',
	    			   bind:{store:'{timeRoundingDayMinsList}'},
	    			   listConfig :{
		        		   minWidth:300
		        	   },
		        	   queryMode:'local',
		    	       valueField:'value',
		    	       displayField:'description',
	    			   fieldLabel:'Time Rounding Punch Mins',
	    			   forceSelection:true,
	    			   allowBlank:false,
	    			   name:'timeRoundingPunchMins'
	    		   },
	    		   {
	    			  xtype:'decimalfield' ,
	    			  fieldLabel:'Travel Hours Min',
	    			  maxLength:9,
	    			  decimalPrecision:2,
	    			  name:'travelHoursMin'
	    		   },
	    		   {
	    			   xtype:'checkbox',
	    			   fieldLabel:'Consec Days from Pev Week',
	    			   name:'prevWkConsecDays'
	    		   },
	    		   {
	    			   xtype:'checkbox',
	    			   fieldLabel:'Sunday is Day 7',
	    			   name:'sundayIsDay7'
	    		   },
	    		   {
	    			   xtype:'checkbox',
	    			   fieldLabel:'Calc Fringes',
	    			   checked:true,
	    			   name:'calcFringes'
	    		   },
	    		   {
	    			   xtype:'checkbox',
	    			   fieldLabel:'Does Not Require Hire Loc',
	    			   name:'doesNotRequireHireLocations'
	    		   },
	    		   {
	    			   xtype:'textfield',
	    			   fieldLabel:'AM Contract Type',
	    			   maxLength:20,
	    			   name:'amContractType'
	    		   }
	    		   ]
	    	   },
	    	   {
	    		   columnWidth:0.5,
	    		   xtype:'container',
	    		   layout:{
	    			    type:'vbox',
	    			    align:'stretch',
	    				pack:'start'
	    		   },
	    		   margin:'0 0 0 10',
	    		   defaults:{
	    			   labelWidth:230,
	    			   xtype:'checkbox',
		    		   inputValue:1,
		    		   uncheckedValue:0
	    		   },
	    		   items:[
	    		          {
		    		           xtype:'checkbox',
		   	    			   fieldLabel:'Gold Time Supported',
		   	    			   name:'goldTimeSupported' 
	    		          },
	    		          {
	    		        	   xtype:'checkbox',
		   	    			   fieldLabel:'Half Day Allowed',
		   	    			   inputValue:1,
		   	    			   unCheckedValue:0,
		   	    			   checked:true,
		   	    			   name:'isHalfDayAllowed' 
	    		          },
	    		          {
	    		        	   xtype:'combo',
	    		        	   bind:{store:'{otRoundingMinsList}'},
	    		        	   listConfig :{
	    		        		   minWidth:300
	    		        	   },
	    		        	   queryMode:'local',
	    		    	       valueField:'value',
	    		    	       displayField:'description',
		   	    			   fieldLabel:'OT Rounding Mins',
		   	    			   forceSelection:true,
			    			   allowBlank:false,
		   	    			   name:'otRoundingMins'  
	    		          },
	    		          {
	    		        	   xtype:'decimalfield',
		   	    			   fieldLabel:'Travel Hours Max',
		   	    			   maxLength:9,
		  	    			   decimalPrecision:2,
		   	    			   name:'travelHoursMax'  
	    		          },
	    		          {
	    		        	   xtype:'checkbox',
		   	    			   fieldLabel:'Same OT Bump rate on premium days',
		   	    			   name:'sameBumpOnPremiumDays' 
	    		          },
	    		          {    
	    		        	   xtype:'checkbox',
		   	    			   fieldLabel:'NDB Allowed',
		   	    			   name:'ndbAllowed' 
	    		          },
	    		          {
	    		        	   xtype:'checkbox',
		   	    			   fieldLabel:'Force Prem OT Based on 10',
		   	    			   name:'isForcePremOtBased10' 
	    		          },
	    		          {
	    		        	   xtype:'checkbox',
		   	    			   fieldLabel:'Hide Drive Time on Timecard',
		   	    			   name:'isHideDriveTime' 
	    		          },
	    		          {
	    		        	   xtype:'checkbox',
		   	    			   fieldLabel:'Is Non Union',
		   	    			   name:'isNonUnion' 
	    		          }
	    		          ]
	    	   }]
	       }
	       
	       ]
});