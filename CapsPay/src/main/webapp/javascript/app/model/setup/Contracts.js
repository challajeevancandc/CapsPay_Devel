/**
 * setup contracts model
 * @author kshahu
 */

Ext.define('CapsPay.model.setup.Contracts',{
	extend:'Ext.data.Model',
	fields:[
	        {name:'id'},
	        {name:'contractName'},
	        {name:'description'},
	        {name:'contractType'},
	        {name:'timeRoundingDayMins'},
	        {name:'timeRoundingPunchMins'},
	        {name:'amContractType'},
	        {name:'updateCount'},
	        {name:'goldTimeSupported'},
	        {name:'travelHoursMin'},
	        {name:'travelHoursMax'},
	        {name:'otRoundingMins'},
	        {name:'prevWkConsecDays'},
	        {name:'sundayIsDay7'},
	        {name:'calcFringes'},
	        {name:'doesNotRequireHireLocations'},
	        {name:'sameBumpOnPremiumDays'},
	        {name:'ndbAllowed'},
	        {name:'isForcePremOtBased10'},
	        {name:'isHideDriveTime'},
	        {name:'isHalfDayAllowed'},
	        {name:'isNonUnion'},
	        {name:'updateUser'},
	        {name:'deleted'},
	        {
	        	name:'updateDatetime',
	        	type: 'date', convert:function(v,record){
	        		return Ext.util.Format.date(new Date(record.data.updateDatetime),Helper.getDefaultDateTimeFormat());
	               }
	        },
	        ]
	
});