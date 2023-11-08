import Link from "next/link";
import About from "../about/page";

export default function New() {

  return (
    <div className="bg-white py-24 sm:py-32">
        <div className='mx-auto max-w-7xl px-6 lg:px-8'>
            <h2 className='text-red-950 text-3xl'>Test</h2>
            <p className='text-red-950'>Her kan jeg skrive litt tekst</p>
            <Link href="/about">About</Link>
        </div>
    </div>
  )
}