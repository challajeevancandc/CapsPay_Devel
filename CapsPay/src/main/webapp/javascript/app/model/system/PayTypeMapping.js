/**
 * This is PayTypeMapping model
 * @author svangara
 */

Ext.define('CapsPay.model.system.PayTypeMapping',{
	extend:'Ext.data.Model',
	fields:[
	        {name:'idgrossMapping'},
	        {name:'idcontract'},
	        {name:'idunioncontract'},
	        {name:'idschedule'},
	        {name:'idscheduleoccupation'},
	        {name:'mealPenalty'},
	        {name:'updateCount'},
	        {name:'htgPayCode'},
	        {name:'gMult'},
	        {name:'dayNumber'},
	        {name:'workStatusDesc'},
	        {name:'payTypeCode'},
	        {name:'actualWork'},
	        {name:'pensionable'},
	        {name:'contractName'},
	        {name:'unionId'},
	        {name:'scheduleName'},
	        {name:'occCode'},
	        {name:'compable'},
	        {name:'taxable'},
	        {name:'billable'},
	        {name:'holidayable'},
	        {name:'vacationable'},
	        {name:'inclGoldHrsInWeeklyGty'},
	        {name:'sortOrder'},

	        {name:'updateUser'},
	        {name:'deleted'},
	        {
	    		name:'updateDatetime',
	        	type: 'date', convert:function(v,record){
	        		return Ext.util.Format.date(new Date(record.data.updateDatetime),Helper.getDefaultDateTimeFormat());
	               }
	        }
	       
	        ]
});