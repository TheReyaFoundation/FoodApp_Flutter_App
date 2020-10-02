import 'package:flutter/material.dart';

class PrivacyPolicy extends StatelessWidget {
  String content = '''Information We Collect and Use
      
Parts of our site invite you to subscribe to our newsletter, obtain more information or apply for a relationship with us through one of our members programs. For our newsletter we obtain and store only your email address. For the other services on our site, we ask for your name, contact information (such as your phone number and address) and information about your business (such as number of employees and markets served). We use this “personal information” offline to evaluate your application or to supply you the information you requested.

Besides this personal information, we also collect information relating to the way you use our site, such as what pages you visit or what information you search for, and information such as your IP address or browser type. However, this data is not associated with your personal information. Instead, we use this “anonymous data” to operate our site and statistically to improve our site, for example by identifying which parts of our site especially interest users as a group.
You may change your email address on file with us as necessary or cancel your request for our newsletter. Other information we collect for your application or to send you information is used offline after you submit it. With your permission, we may also use contact information to send you information about our products and services. Even if you choose not to receive such information from us, we reserve the right to use your contact information if we consider it necessary to send you crucial information or in other unusual circumstances. Our site is not intended for use by children.

Sharing Information

We do not allow unaffiliated companies to use your personal information without your permission. When we collect the information, we may ask whether we can share it with third parties and affiliates who may offer products or services of interest. Should F1W Online Services Private Limitedsell a business unit which uses your personal information, or if F1W Online Services Private Limited  were acquired by another company, then the information relating to that business would be transferred to the other company and would become subject to their policies.
We may use vendors to help with our newsletter and other activities related to this site, for example, by generating the newsletter emailed to our subscriber list or analysing what our users’ needs are. In that case, we only permit third parties to use personal information to provide the relevant product or service.
We also share anonymous data concerning our users in the aggregate with business partners and others interested in how our site is used. We do not disclose this anonymous data in any form that could identify you.
We may be required to disclose information to law enforcement or in response to a court order or other government requirement. We may also disclose information which in our judgment is necessary to avoid liability or injury to our company or our customers.

Revising Information

To revise your address for our newsletter, please visit the “subscribe” page on our site. While we may retain some or all the other information you supply (for example, if you are accepted into our Alliance Partner program), it is not available for revision through this web site. If you wish to change information, we have about you and you have a business relationship with us, please tell your usual business contact your new address or other change. Otherwise, for example if you have a new address or no longer want to receive our mailings, please email us info@nexgsolution.com

Security

We keep personal information concerning you on a secure server. It is protected by a firewall and other electronic security from unauthorized access through the Internet or our network. It is also physically secured against intruders. Our staff is provided access on a “need to know” basis only. These policies may not apply to information that is transferred offline, such as information we obtain from the Alliance Partner application.


Modifications

F1W Online Services Private Limited may in the future alter or add to this Privacy Policy, especially as we add new services to our site. Accordingly, please check this part of our site from time to time to see if there has been a change.
CONTACT
+91 9319765541
info@fac1word.com

''';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Privacy Policy'),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(20.0),
          child: Text(
            content,
            style: TextStyle(
                fontFamily: 'Calibre',
                fontSize: 18.0,
                fontWeight: FontWeight.w500),
          ),
        ),
      ),
    );
  }
}
