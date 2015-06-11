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
	        {name:'travelHoursMin',type:'float'},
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
	        {name:'updateDateTime'},
	        {name:'deleted'}
	        ]
	
});