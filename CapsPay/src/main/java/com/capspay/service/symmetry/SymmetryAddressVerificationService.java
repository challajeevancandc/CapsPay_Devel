package com.capspay.service.symmetry;

import com.capspay.service.symmetry.impl.AddressVerificationData;
import com.symmetry.ste.STEException;

public interface SymmetryAddressVerificationService {

	AddressVerificationData geoCodeAddress(AddressVerificationData addressVerificationData) throws STEException;

	AddressVerificationData geoCodeAddressNew(AddressVerificationData addressVerificationData) throws STEException;

	AddressVerificationData psdCode(AddressVerificationData avd) throws STEException;
}
