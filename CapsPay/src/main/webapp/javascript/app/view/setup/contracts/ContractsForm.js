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
				anchor:'70%'
	       },
	       {
	    	   xtype:'textarea',
	    	   fieldLabel:'Description',
	    	   allowBlank:false,
	    	   labelWidth:180,
	    	   name:'description',
	    	   anchor:'70%'
	       },
	       {
	    	   xtype:'panel',
	    	   anchor:'70%',
	    	   layout:'column',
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
	    			   labelWidth:180
	    		   },
	    		   items:[{
	    			   xtype:'combo',
	    			   fieldLabel:'Contract Type',
	    			   forceSelection:true,
	    			   allowBlank:false,
	    			   name:'contractType'
	    		   },
	    		   {
	    			   xtype:'combo',
	    			   fieldLabel:'Time Rounding Day Mins',
	    			   forceSelection:true,
	    			   allowBlank:false,
	    			   name:'timeRoundingDayMins'
	    		   },
	    		   {
	    			   xtype:'combo',
	    			   fieldLabel:'Time Rounding Punch Mins',
	    			   forceSelection:true,
	    			   allowBlank:false,
	    			   name:'timeRoundingPunchMins'
	    		   },
	    		   {
	    			  xtype:'app-decimalfield' ,
	    			  fieldLabel:'Travel Hours Min',
	    			  //hideTrigger:true,
	    			  //minValue: 0, //prevents negative numbers
	    			  //keyNavEnabled: false,
  	    			  //mouseWheelEnabled: false,
	    			  // value:'0.00',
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
	    			   labelWidth:230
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
		   	    			   checked:true,
		   	    			   name:'isHalfDayAllowed' 
	    		          },
	    		          {
	    		        	   xtype:'combo',
		   	    			   fieldLabel:'OT Rounding Mins',
		   	    			   forceSelection:true,
			    			   allowBlank:false,
		   	    			   name:'otRoundingMins'  
	    		          },
	    		          {
	    		        	   xtype:'app-decimalfield',
		   	    			   fieldLabel:'Travel Hours Max',
		   	    			  /* hideTrigger:true,
		   	    			   minValue: 0, //prevents negative numbers
			    			   keyNavEnabled: false,
		  	    			   mouseWheelEnabled: false,
		  	    			   value:'0.00',*/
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