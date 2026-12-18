// script to download data files during build
import fs from 'fs';
import { Readable } from 'stream';
import { finished } from 'stream/promises';

async function download(game, file) {
    const params = { method: 'GET' };
    const arg1 = process?.argv[2];
    if (arg1) params.headers = { 'User-Agent': arg1 };

    const response = await fetch('https://www.dataforazeroth.com/' + game + '/addon/' + file, params);
    if (response.status !== 200) throw 'HTTP failed ' + response.status;

    const stream = fs.createWriteStream('db/' + game + '/' + file);
    return finished(Readable.fromWeb(response.body).pipe(stream));
}

await download('retail', 'max.lua');
await download('retail', 'us.lua');
await download('retail', 'eu.lua');
await download('retail', 'tw.lua');
await download('retail', 'kr.lua');

await download('forever', 'max.lua');
await download('forever', 'us.lua');
await download('forever', 'eu.lua');
await download('forever', 'tw.lua');
await download('forever', 'kr.lua');