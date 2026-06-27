#!/usr/bin/env bash
# identifier: Captive Portal
# description: Creates an "evil twin" access point.

# >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
CaptivePortalJammerInterfaceQuery="STEP 1/8 — Jammer Interface\n${FLUXIONVLine} ${CCyn}Role:${CClr} This interface will send continuous deauthentication packets\n${FLUXIONVLine}       to disconnect clients from the real AP, forcing them onto\n${FLUXIONVLine}       the rogue AP. It must support monitor mode + packet injection.\n${FLUXIONVLine} ${CCyn}Tip:${CClr}  Any WiFi adapter in monitor mode works. If you only have\n${FLUXIONVLine}       one adapter it will serve as both jammer and AP.\n${FLUXIONVLine}\n${FLUXIONVLine} Select an interface for jamming"
CaptivePortalAccessPointInterfaceQuery="STEP 3/8 — Rogue AP Interface\n${FLUXIONVLine} ${CCyn}Role:${CClr} This interface broadcasts the fake WiFi network with the\n${FLUXIONVLine}       same SSID as the target. Clients connect here and are\n${FLUXIONVLine}       redirected to the login page (captive portal).\n${FLUXIONVLine} ${CCyn}Tip:${CClr}  If you only have one adapter it can be shared with the\n${FLUXIONVLine}       jammer using a virtual interface (created automatically).\n${FLUXIONVLine}\n${FLUXIONVLine} Select an interface for the access point"
CaptivePortalCannotStartInterfaceError="${CRed}Unable to start captive portal interface$CClr, returning!"
CaptivePortalStaringAPServiceNotice="Starting Captive Portal access point service..."
CaptivePortalStaringAPRoutesNotice="Starting Captive Portal access point routes..."
CaptivePortalStartingDHCPServiceNotice="Starting access point DHCP service as daemon..."
CaptivePortalStartingDNSServiceNotice="Starting access point DNS service as daemon..."
CaptivePortalStartingWebServiceNotice="Starting access point captive portal as daemon..."
CaptivePortalStartingJammerServiceNotice="Starting access point jammer as daemon..."
CaptivePortalStartingAuthenticatorServiceNotice="Starting authenticator script..."
# >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
CaptivePortalAPServiceQuery="Select an access point service"
CaptivePortalAPServiceHostapdOption="Rogue AP - hostapd (${CGrn}recommended$CClr)"
CaptivePortalAPServiceAirbaseOption="Rogue AP - airbase-ng (${CYel}slow$CClr)"
# >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
CaptivePortalVerificationMethodQuery="Select a password verification method"
CaptivePortalVerificationMethodPyritOption="hash - pyrit"
CaptivePortalVerificationMethodCowpattyOption="hash - cowpatty (${CGrn}recommended$CClr)"
CaptivePortalVerificationMethodAircrackNG="hash - aircrack-ng (${CYel}unreliable${CClr})"
# >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
CaptivePortalCertificateSourceQuery="Select SSL certificate source for captive portal."
CaptivePortalCertificateSourceGenerateOption="Create an SSL certificate (HTTPS — browser warning)"
CaptivePortalCertificateSourceRescanOption="Detect SSL certificate (${CClr}search again$CGry)"
CaptivePortalCertificateSourceDisabledOption="None — disable SSL (${CGrn}recommended$CGry, plain HTTP)"
CaptivePortalUIQuery="Select a captive portal interface for the rogue network."
CaptivePortalGenericInterfaceOption="Generic Portal"
# >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>
CaptivePortalConnectivityQuery="Select an internet connectivity type for the rogue network."
CaptivePortalConnectivityDisconnectedOption="disconnected — no internet on rogue AP (${CGrn}recommended$CClr)"
CaptivePortalConnectivityEmulatedOption="emulated — fake connectivity check response"
# >>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>

# FLUXSCRIPT END
