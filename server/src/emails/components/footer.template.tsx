import * as React from 'react';
import { Link, Text } from 'react-email';
import { SOURCE_CODE_URL, SUPPORT_EMAIL } from 'src/constants.js';

export const ImmichFooter = () => (
  <>
    <Text className="text-center text-sm text-immich-footer">
      Need help? Write to <Link href={`mailto:${SUPPORT_EMAIL}`}>{SUPPORT_EMAIL}</Link>
    </Text>

    <Text className="text-center text-sm text-immich-footer">
      Amarcord is based on <Link href="https://immich.app">Immich</Link>, available under the GNU AGPL v3 license.{' '}
      <Link href={SOURCE_CODE_URL}>Source code</Link>
    </Text>
  </>
);
